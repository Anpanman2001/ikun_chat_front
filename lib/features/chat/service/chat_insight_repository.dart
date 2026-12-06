import '../../../core/network/api_client.dart';
import '../model/chat_insight.dart';

/// 聊天洞察接口异常，携带 HTTP 状态码以便上层区分 404。
class InsightException implements Exception {
  const InsightException(this.message, this.statusCode);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// 聊天洞察接口：AI 摘要与会话列表。
class ChatInsightRepository {
  ChatInsightRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<AiSummary> fetchAiSummary() async {
    final result = await _api.get<AiSummary>(
      '/api/messages/ai-summary',
      fromJson: (json) => AiSummary.fromJson(json as Map<String, dynamic>),
    );
    return result.when(
      success: (data) => data,
      failure: (statusCode, message) =>
          throw InsightException(message, statusCode),
    );
  }

  Future<void> markSessionRead(int senderId) async {
    final result = await _api.post<bool>(
      '/api/messages/sessions/$senderId/read',
      fromJson: (_) => true,
    );
    result.when(
      success: (_) => true,
      failure: (statusCode, message) =>
          throw InsightException(message, statusCode),
    );
  }

  Future<List<ChatSessionSummary>> fetchSessions() async {
    final result = await _api.get<List<ChatSessionSummary>>(
      '/api/messages/sessions',
      fromJson: (json) => (json as List)
          .map((e) => ChatSessionSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    return result.when(
      success: (data) => data,
      failure: (statusCode, message) =>
          throw InsightException(message, statusCode),
    );
  }
}
