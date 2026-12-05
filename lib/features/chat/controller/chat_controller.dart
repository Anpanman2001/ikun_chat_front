import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:image_picker/image_picker.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:uuid/uuid.dart';

import '../../../core/notification/notification_service.dart';
import '../../auth/service/auth_service.dart';
import '../service/chat_service.dart';

/// 聊天页状态与业务逻辑：消息列表、Socket.IO、HTTP 轮询、发送与上传。
class ChatController extends ChangeNotifier {
  ChatController({required String userId, required String userName})
    : _userId = userId,
      _userName = userName {
    _currentUser = _buildCurrentUser();
  }

  final String _userId;
  final String _userName;
  final Uuid _uuid = const Uuid();
  final ImagePicker _imagePicker = ImagePicker();
  final List<types.Message> _messages = [];
  final Set<String> _seenIds = {};

  late final types.User _currentUser;
  io.Socket? _socket;
  Timer? _pollTimer;
  bool _disposed = false;
  bool _initialized = false;
  bool _connected = false;
  bool _isUploading = false;
  String? _errorMessage;

  /// 需要展示 toast 时由 view 注入，controller 不依赖 BuildContext。
  void Function(String message)? onActionError;

  List<types.Message> get messages => List.unmodifiable(_messages);
  types.User get currentUser => _currentUser;
  bool get initialized => _initialized;
  bool get connected => _connected;
  bool get isUploading => _isUploading;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    await _loadMessages();
    _connectSocket();
    _startPolling();
    _initialized = true;
    _notify();
  }

  Future<void> retry() async {
    _errorMessage = null;
    _notify();
    await _loadMessages();
    if (_socket != null && !_socket!.connected) _socket!.connect();
  }

  void sendText(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final tempId = _uuid.v4();
    final localMessage = types.TextMessage(
      author: _currentUser,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: tempId,
      text: trimmed,
    );
    _addLocal(localMessage);

    ChatService.sendMessage(text: trimmed)
        .then((serverMessage) {
          _replaceLocal(tempId, serverMessage);
        })
        .catchError((Object e) {
          if (e is UnauthorizedException) return;
          debugPrint('发送消息失败: $e');
          _markFailed(tempId, isImage: false);
          onActionError?.call('发送失败，请重试');
        });
  }

  Future<void> sendImage() async {
    if (_isUploading) return;

    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
    if (picked == null || _disposed) return;

    final tempId = _uuid.v4();
    final size = await File(picked.path).length();
    _addLocal(
      types.ImageMessage(
        author: _currentUser,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: tempId,
        uri: picked.path,
        name: picked.name,
        size: size,
      ),
    );

    _isUploading = true;
    _notify();
    try {
      final uploadResult = await ChatService.uploadImage(picked.path);
      final serverMessage = await ChatService.sendMessage(
        imageUrl: uploadResult['image_url'] as String,
      );
      _replaceLocal(tempId, serverMessage);
    } catch (e) {
      debugPrint('图片上传失败: $e');
      _markFailed(tempId, isImage: true);
      onActionError?.call('图片发送失败，请重试');
    } finally {
      _isUploading = false;
      _notify();
    }
  }

  types.User _buildCurrentUser() {
    final nickname = AuthService.nickname ?? _userName;
    final avatar = AuthService.avatarUrl;
    return types.User(
      id: _userId,
      firstName: nickname,
      imageUrl: avatar != null && avatar.isNotEmpty
          ? (avatar.startsWith('/') ? '${ChatService.baseUrl}$avatar' : avatar)
          : null,
    );
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await ChatService.fetchMessages();
      _messages
        ..clear()
        ..addAll(messages);
      _seenIds
        ..clear()
        ..addAll(messages.map((m) => m.id));
      _sortMessages();
      _errorMessage = null;
      _notify();
    } catch (e) {
      if (e is UnauthorizedException) return;
      debugPrint('加载消息失败: $e');
      if (_messages.isEmpty) {
        _errorMessage = '无法连接到服务器，请检查网络';
        _notify();
      }
    }
  }

  void _connectSocket() {
    _socket = io.io(ChatService.wsUrl);
    _socket!.onConnect((_) {
      _connected = true;
      _notify();
    });
    _socket!.onConnectError((err) {
      debugPrint('Socket 连接失败(将用轮询): $err');
    });
    _socket!.on('new_message', (data) {
      if (data != null) _addIncomingMessage(data);
    });
    _socket!.onDisconnect((_) {
      _connected = false;
      _notify();
    });
    _socket!.onReconnect((_) => _pollLatest());
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _pollLatest(),
    );
  }

  Future<void> _pollLatest() async {
    try {
      final latest = await ChatService.fetchMessages();
      for (final message in latest) {
        if (_seenIds.contains(message.id)) continue;
        _seenIds.add(message.id);
        _addLocal(message, notify: false);
        if (message.author.id != _userId) {
          final text = message is types.TextMessage ? message.text : '[图片]';
          NotificationService.showNotification(
            title: message.author.firstName ?? '未知用户',
            body: text,
          );
        }
      }
      if (_errorMessage != null && _messages.isNotEmpty) {
        _errorMessage = null;
      }
      _notify();
    } catch (_) {}
  }

  void _addIncomingMessage(dynamic data) {
    final json = Map<String, dynamic>.from(data as Map);
    final serverId = json['id'].toString();
    if (_seenIds.contains(serverId)) return;
    _seenIds.add(serverId);

    _addLocal(ChatService.parseIncomingMessage(json), notify: false);

    final senderId = json['user_id']?.toString();
    if (senderId != _userId) {
      NotificationService.showNotification(
        title: json['sender_nickname'] ?? json['user_name'] ?? '未知用户',
        body: json['text'] ?? '[图片]',
      );
    }
    _notify();
  }

  void _addLocal(types.Message message, {bool notify = true}) {
    _messages.add(message);
    _sortMessages();
    if (notify) _notify();
  }

  void _replaceLocal(String tempId, types.Message serverMessage) {
    final index = _messages.indexWhere((m) => m.id == tempId);
    if (index == -1) return;
    _messages[index] = serverMessage;
    _seenIds.add(serverMessage.id);
    _sortMessages();
    _notify();
  }

  void _markFailed(String tempId, {required bool isImage}) {
    final index = _messages.indexWhere((m) => m.id == tempId);
    if (index == -1) return;
    final message = _messages[index];
    _messages[index] = isImage
        ? (message as types.ImageMessage).copyWith(metadata: {'failed': true})
        : (message as types.TextMessage).copyWith(metadata: {'failed': true});
    _notify();
  }

  void _sortMessages() {
    _messages.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    _socket?.dispose();
    super.dispose();
  }
}
