import '../../../core/network/api_client.dart';
import '../model/welfare_task.dart';

/// 福利任务接口。
class WelfareTaskRepository {
  WelfareTaskRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<WelfareTask>> fetchTasks() async {
    final result = await _api.get<List<WelfareTask>>(
      '/api/welfare/tasks',
      fromJson: (json) => (json as List)
          .map((e) => WelfareTask.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    return result.when(
      success: (data) => data,
      failure: (_, message) => throw Exception(message),
    );
  }

  Future<WelfareTask> claimTask(String id) async {
    final result = await _api.post<WelfareTask>(
      '/api/welfare/tasks/$id/claim',
      fromJson: (json) => WelfareTask.fromJson(json as Map<String, dynamic>),
    );
    return result.when(
      success: (data) => data,
      failure: (_, message) => throw Exception(message),
    );
  }
}
