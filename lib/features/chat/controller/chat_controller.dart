import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import 'package:image_picker/image_picker.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:uuid/uuid.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/config/app_config.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/network/unauthorized_exception.dart';
import '../../../core/notification/notification_service.dart';
import '../../../core/state/auth_controller.dart';
import '../../../core/utils/app_logger.dart';
import '../model/chat_state.dart';
import '../service/chat_insight_repository.dart';
import '../service/chat_repository.dart';
import '../widget/chat_composer.dart';

/// 聊天页 Controller：持有 State、调用 Repository、输出 ViewModel。
class ChatController extends ChangeNotifier {
  ChatController({
    required String userId,
    required String userName,
    ChatRepository? repository,
    ChatInsightRepository? insightRepository,
    AuthController? auth,
    ImagePicker? imagePicker,
    Uuid? uuid,
  }) : _userId = userId,
       _userName = userName,
       _repository = repository ?? ChatRepository(),
       _insightRepository = insightRepository ?? ChatInsightRepository(),
       _auth = auth ?? AuthController.instance,
       _imagePicker = imagePicker ?? ImagePicker(),
       _uuid = uuid ?? const Uuid() {
    _auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    notifyListeners();
  }

  final String _userId;
  final String _userName;
  final ChatRepository _repository;
  final ChatInsightRepository _insightRepository;
  final AuthController _auth;
  final ImagePicker _imagePicker;
  final Uuid _uuid;

  final Set<String> _seenIds = {};
  io.Socket? _socket;
  Timer? _pollTimer;
  bool _polling = false;
  bool _pollInFlight = false;
  DateTime? _lastSocketErrorLog;
  bool _disposed = false;

  ChatState _state = const ChatState();
  ChatState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ViewModel
  // ---------------------------------------------------------------------------

  types.User get currentUser => _buildCurrentUser();

  ChatComposerData get composerData => ChatComposerData(
    isUploading: _state.isUploading,
    hint: AppL10n.require.chatInputHint,
  );

  bool get showLoading => !_state.initialized;
  bool get showLoadError =>
      _state.initialized &&
      _state.errorMessage != null &&
      _state.messages.isEmpty;

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> initialize() async {
    await _loadMessages();
    if (_disposed) return;
    _connectSocket();
    _state = _state.copyWith(initialized: true);
    notifyListeners();
  }

  Future<void> retry() async {
    _state = _state.copyWith(clearError: true);
    notifyListeners();
    await _loadMessages();
    if (_disposed) return;
    if (_socket != null && !_socket!.connected) _socket!.connect();
  }

  void sendText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final tempId = _uuid.v4();
    AnalyticsService.instance.event(AnalyticsEvents.chatSendText, {
      'length': trimmed.length,
    });
    _addLocal(
      types.TextMessage(
        author: currentUser,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: tempId,
        text: trimmed,
      ),
    );

    _repository
        .sendMessage(text: trimmed)
        .then(_replaceLocal(tempId))
        .catchError(
          (Object e) => _handleSendFailure(tempId, e, isImage: false),
        );
  }

  Future<void> sendImage() async {
    if (_state.isUploading) return;

    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (picked == null || _disposed) return;

    final tempId = _uuid.v4();
    final size = await File(picked.path).length();
    AnalyticsService.instance.event(AnalyticsEvents.chatSendImage, {
      'size': size,
    });
    _addLocal(
      types.ImageMessage(
        author: currentUser,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: tempId,
        uri: picked.path,
        name: picked.name,
        size: size,
      ),
    );

    _state = _state.copyWith(isUploading: true);
    notifyListeners();
    try {
      final imageUrl = await _repository.uploadImage(picked.path);
      final serverMessage = await _repository.sendMessage(imageUrl: imageUrl);
      _replaceLocal(tempId)(serverMessage);
    } catch (e) {
      AppLogger.error('ChatUpload', '图片上传失败', e);
      _handleSendFailure(tempId, e, isImage: true);
    } finally {
      _state = _state.copyWith(isUploading: false);
      notifyListeners();
    }
  }

  String _insightErrorMessage(Object error, String Function(String) detail) {
    if (error is InsightException && error.statusCode == 404) {
      return AppL10n.require.chatInsightUnavailable;
    }
    return detail('$error');
  }

  Future<void> loadAiSummary() async {
    try {
      final summary = await _insightRepository.fetchAiSummary();
      if (_disposed) return;
      _state = _state.copyWith(aiSummary: summary);
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      _state = _state.copyWith(
        clearAiSummary: true,
        actionError: _insightErrorMessage(
          e,
          AppL10n.require.chatAiSummaryFailed,
        ),
      );
      notifyListeners();
    }
  }

  Future<void> loadSessions() async {
    try {
      final sessions = await _insightRepository.fetchSessions();
      if (_disposed) return;
      _state = _state.copyWith(sessions: sessions);
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: _insightErrorMessage(
          e,
          AppL10n.require.chatSessionsFailed,
        ),
      );
      notifyListeners();
    }
  }

  Future<void> markSessionRead(int senderId) async {
    try {
      await _insightRepository.markSessionRead(senderId);
      await loadSessions();
    } catch (e) {
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: _insightErrorMessage(
          e,
          AppL10n.require.chatSessionsFailed,
        ),
      );
      notifyListeners();
    }
  }

  void clearAiSummary() {
    _state = _state.copyWith(clearAiSummary: true);
    notifyListeners();
  }

  void clearActionError() => _state = _state.copyWith(clearActionError: true);

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  types.User _buildCurrentUser() {
    final nickname = _auth.nickname ?? _userName;
    final avatar = _auth.avatarUrl;
    return types.User(
      id: _userId,
      firstName: nickname,
      imageUrl: avatar != null && avatar.isNotEmpty
          ? (avatar.startsWith('/') ? '${AppConfig.baseUrl}$avatar' : avatar)
          : null,
    );
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await _repository.fetchMessages();
      if (_disposed) return;
      _seenIds
        ..clear()
        ..addAll(messages.map((m) => m.id));
      _state = _state.copyWith(messages: _sorted(messages), clearError: true);
      notifyListeners();
    } catch (e) {
      if (e is UnauthorizedException) return;
      AppLogger.error('ChatLoad', '加载消息失败', e);
      if (_state.messages.isEmpty) {
        _state = _state.copyWith(errorMessage: AppL10n.require.chatLoadError);
        notifyListeners();
      }
    }
  }

  void _connectSocket() {
    _socket = io.io(ChatRepository.wsUrl);
    _socket!.onConnect((_) {
      if (_disposed) return;
      _stopPolling();
      _state = _state.copyWith(connected: true);
      notifyListeners();
    });
    _socket!.onConnectError((err) {
      if (_disposed) return;
      _logSocketErrorThrottled(err.toString());
      _startPolling();
    });
    _socket!.on('new_message', (data) {
      if (_disposed || data == null) return;
      _addIncomingMessage(data);
    });
    _socket!.onDisconnect((_) {
      if (_disposed) return;
      _state = _state.copyWith(connected: false);
      notifyListeners();
      _startPolling();
    });
    _socket!.onReconnect((_) {
      if (!_disposed) _pollLatest();
    });
  }

  void _startPolling() {
    if (_polling || _disposed) return;
    _polling = true;
    _pollTimer = Timer.periodic(
      const Duration(seconds: _Constants.pollIntervalSeconds),
      (_) => _pollLatest(),
    );
  }

  void _stopPolling() {
    _polling = false;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _logSocketErrorThrottled(Object err) {
    final now = DateTime.now();
    final last = _lastSocketErrorLog;
    if (last != null &&
        now.difference(last) <
            const Duration(seconds: _Constants.socketErrorLogIntervalSeconds)) {
      return;
    }
    _lastSocketErrorLog = now;
    AppLogger.error('ChatSocket', '连接失败，已切换轮询兜底', err);
  }

  Future<void> _pollLatest() async {
    if (_pollInFlight || _disposed) return;
    _pollInFlight = true;
    try {
      final latest = await _repository.fetchMessages();
      if (_disposed) return;
      final newMessages = <types.Message>[];
      for (final message in latest) {
        if (_seenIds.contains(message.id)) continue;
        _seenIds.add(message.id);
        newMessages.add(message);
        if (message.author.id != _userId) {
          final l10n = AppL10n.require;
          final text = message is types.TextMessage
              ? message.text
              : l10n.chatImagePlaceholder;
          NotificationService.showNotification(
            title: message.author.firstName ?? l10n.chatUnknownUser,
            body: text,
          );
        }
      }
      if (newMessages.isEmpty) return;
      _state = _state.copyWith(
        messages: _sorted([..._state.messages, ...newMessages]),
        clearError: true,
      );
      notifyListeners();
    } catch (e) {
      if (!_disposed && e is! UnauthorizedException) {
        AppLogger.error('ChatPoll', '轮询最新消息失败', e);
      }
    } finally {
      _pollInFlight = false;
    }
  }

  void _addIncomingMessage(dynamic data) {
    if (data is! Map) return;
    final json = Map<String, dynamic>.from(data);
    final rawId = json['id'];
    if (rawId == null) return;
    final serverId = rawId.toString();
    if (serverId.isEmpty || _seenIds.contains(serverId)) return;
    _seenIds.add(serverId);

    _addLocal(ChatRepository.parseIncomingMessage(json));

    final senderId = json['user_id']?.toString();
    if (senderId != _userId) {
      final l10n = AppL10n.require;
      NotificationService.showNotification(
        title:
            (json['sender_nickname'] ??
                    json['user_name'] ??
                    l10n.chatUnknownUser)
                .toString(),
        body: (json['text'] ?? l10n.chatImagePlaceholder).toString(),
      );
    }
  }

  void _addLocal(types.Message message) {
    _state = _state.copyWith(messages: _sorted([..._state.messages, message]));
    notifyListeners();
  }

  void Function(types.Message) _replaceLocal(String tempId) => (serverMessage) {
    if (_disposed) return;
    final messages = [..._state.messages];
    final index = messages.indexWhere((m) => m.id == tempId);
    if (index == -1) return;
    messages[index] = serverMessage;
    // 回显可能在 HTTP 响应之前插入同一条服务端消息，全局按 serverId 去重。
    final deduped = <String>{};
    final unique = <types.Message>[];
    for (final message in messages) {
      if (deduped.add(message.id)) unique.add(message);
    }
    _seenIds.add(serverMessage.id);
    _state = _state.copyWith(messages: _sorted(unique));
    notifyListeners();
  };

  void _handleSendFailure(String tempId, Object e, {required bool isImage}) {
    if (_disposed || e is UnauthorizedException) return;
    AppLogger.error('ChatSend', '发送消息失败', e);
    final messages = [..._state.messages];
    final index = messages.indexWhere((m) => m.id == tempId);
    if (index != -1) {
      final message = messages[index];
      messages[index] = isImage
          ? (message as types.ImageMessage).copyWith(metadata: {'failed': true})
          : (message as types.TextMessage).copyWith(metadata: {'failed': true});
    }
    final l10n = AppL10n.require;
    _state = _state.copyWith(
      messages: messages,
      actionError: isImage ? l10n.chatImageSendFailed : l10n.chatSendFailed,
    );
    notifyListeners();
  }

  static List<types.Message> _sorted(List<types.Message> messages) {
    final sorted = [...messages];
    sorted.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
    return sorted;
  }

  @override
  void dispose() {
    _disposed = true;
    _auth.removeListener(_onAuthChanged);
    _stopPolling();
    _socket?.dispose();
    super.dispose();
  }
}

abstract class _Constants {
  static const int pollIntervalSeconds = 2;
  static const int socketErrorLogIntervalSeconds = 30;
}
