import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/unauthorized_exception.dart';
import '../../../models/chat_message.dart';

/// 聊天消息的唯一数据入口：HTTP、Socket.IO 与 UI 转换共用同一份解析逻辑。
class MessageRepository {
  MessageRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<ChatMessageDto>> fetchDtos() async {
    final result = await _api.get<List<dynamic>>(
      '/api/messages',
      fromJson: (json) => (json as List?) ?? const [],
    );
    return result.when(
      success: (list) => list.map(parseDto).toList(),
      failure: (status, message) => throw _failure(status, message),
    );
  }

  Future<ChatMessageDto> send({String? text, String? imageUrl}) async {
    final body = <String, dynamic>{};
    if (text != null && text.isNotEmpty) body['text'] = text;
    if (imageUrl != null && imageUrl.isNotEmpty) body['image_url'] = imageUrl;

    final result = await _api.post<Map<String, dynamic>>(
      '/api/messages',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: body,
    );
    return result.when(
      success: parseDto,
      failure: (status, message) => throw _failure(status, message),
    );
  }

  Future<({String imageUrl, String filename, int size})> upload(
    String filePath,
  ) async {
    final result = await _api.upload<Map<String, dynamic>>(
      '/api/upload',
      filePath: filePath,
      field: 'image',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
    );
    return result.when(
      success: (json) => (
        imageUrl: json['image_url'] as String,
        filename: json['filename'] as String,
        size: (json['size'] as num?)?.toInt() ?? 0,
      ),
      failure: (status, message) => throw _failure(status, message),
    );
  }

  static ChatMessageDto parseDto(dynamic json) =>
      ChatMessageDto.fromJson(Map<String, dynamic>.from(json as Map));

  /// Socket.IO 推送与 HTTP 响应共用的 UI 消息转换。
  static types.Message toUiMessage(ChatMessageDto dto) {
    final author = types.User(
      id: dto.userId,
      firstName: dto.senderNickname ?? dto.userName,
      imageUrl: absoluteUrl(dto.senderAvatar),
    );
    final createdAt = dto.createdAtTime.millisecondsSinceEpoch;

    if (dto.imageUrl != null && dto.imageUrl!.isNotEmpty) {
      final raw = dto.imageUrl!;
      return types.ImageMessage(
        author: author,
        createdAt: createdAt,
        id: dto.id,
        uri: absoluteUrl(raw) ?? raw,
        name: raw.split('/').last,
        size: 0,
      );
    }

    return types.TextMessage(
      author: author,
      createdAt: createdAt,
      id: dto.id,
      text: dto.text ?? '',
    );
  }

  static types.Message parseUiMessage(dynamic json) =>
      toUiMessage(parseDto(json));

  /// 按时间倒序（flutter_chat_ui 约定 index 0 为最新）。
  static List<ChatMessageDto> sortNewestFirst(
    Iterable<ChatMessageDto> messages,
  ) {
    final sorted = messages.toList()
      ..sort((a, b) => b.createdAtTime.compareTo(a.createdAtTime));
    return sorted;
  }

  static String? absoluteUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    return path.startsWith('/') ? '${AppConfig.baseUrl}$path' : path;
  }

  static Object _failure(int? status, String message) {
    if (status == 401 || status == 403) {
      return const UnauthorizedException();
    }
    return Exception(message);
  }
}
