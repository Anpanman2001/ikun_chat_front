import '../../../core/network/api_client.dart';
import '../model/profile_stats.dart';

/// 用户统计接口：从游戏服务读取最高分与排名。
class ProfileStatsRepository {
  ProfileStatsRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<ProfileStats> fetchStats() async {
    final result = await _api.get<ProfileStats>(
      '/api/game/stats',
      fromJson: (json) => ProfileStats.fromJson(json as Map<String, dynamic>),
    );
    return result.when(
      success: (data) => data,
      failure: (_, message) => throw Exception(message),
    );
  }
}
