import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/unauthorized_exception.dart';
import 'message_repository.dart';
import '../../../models/game_score.dart';
import '../../../models/user_model.dart';

export '../../../core/network/unauthorized_exception.dart';

/// 旧调用面的兼容服务，内部统一走 ApiClient 与 MessageRepository。
class ChatService {
  static String get baseUrl => AppConfig.baseUrl;
  static String get wsUrl => AppConfig.baseUrl;

  static final ApiClient _api = ApiClient.instance;
  static final MessageRepository _messages = MessageRepository();

  static Future<List<types.Message>> fetchMessages() async {
    final dtos = await _messages.fetchDtos();
    return dtos.map(MessageRepository.toUiMessage).toList();
  }

  static Future<Map<String, dynamic>> uploadImage(String filePath) async {
    final result = await _messages.upload(filePath);
    return {
      'image_url': result.imageUrl,
      'filename': result.filename,
      'size': result.size,
    };
  }

  static Future<types.Message> sendMessage({
    String? text,
    String? imageUrl,
  }) async {
    final dto = await _messages.send(text: text, imageUrl: imageUrl);
    return MessageRepository.toUiMessage(dto);
  }

  static Future<UserModel> getUserProfile() async {
    final result = await _api.get<Map<String, dynamic>>(
      '/api/user/profile',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
    );
    return UserModel.fromJson(_unwrap(result, '获取用户信息失败'));
  }

  static Future<String> updateNickname(String nickname) async {
    final result = await _api.put<Map<String, dynamic>>(
      '/api/user/nickname',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: {'nickname': nickname},
    );
    return _unwrap(result, '修改昵称失败')['nickname'] as String;
  }

  static Future<String?> updateAvatar(String? avatarUrl) async {
    final result = await _api.put<Map<String, dynamic>>(
      '/api/user/avatar',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: {'avatar_url': avatarUrl},
    );
    return _unwrap(result, '修改头像失败')['avatar_url'] as String?;
  }

  static Future<void> submitScore(int score) async {
    final result = await _api.post<Map<String, dynamic>>(
      '/api/game/score',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: {'score': score},
    );
    _unwrap(result, '提交分数失败');
  }

  static Future<List<GameScore>> getLeaderboard() async {
    final result = await _api.get<List<dynamic>>(
      '/api/game/leaderboard',
      fromJson: (json) => (json as List?) ?? const [],
    );
    return _unwrap(result, '获取排行榜失败')
        .map((e) => GameScore.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<Map<String, dynamic>> getMyRank() async {
    final result = await _api.get<Map<String, dynamic>>(
      '/api/game/my-rank',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
    );
    return _unwrap(result, '获取排名失败');
  }

  /// Socket.IO 推送解析，与 HTTP 共用 ChatMessageDto。
  static types.Message parseIncomingMessage(dynamic json) =>
      MessageRepository.parseUiMessage(json);

  static T _unwrap<T>(ApiResult<T> result, String fallback) => result.when(
    success: (data) => data,
    failure: (status, message) {
      if (status == 401 || status == 403) {
        throw const UnauthorizedException();
      }
      throw Exception(message.isEmpty ? fallback : message);
    },
  );
}
