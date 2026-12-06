import '../../../core/network/api_client.dart';
import '../model/chat_insight.dart';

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
      failure: (_, message) => throw Exception(message),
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
      failure: (_, message) => throw Exception(message),
    );
  }
}
