import '../../../core/localization/app_l10n.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../models/game_score.dart';

/// 排行榜数据入口，可注入 ApiClient 便于测试。
class LeaderboardRepository {
  LeaderboardRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<({List<GameScore> list, Map<String, dynamic> myRank})> load() async {
    final results = await Future.wait([
      _api.get<List<dynamic>>(
        '/api/game/leaderboard',
        fromJson: (json) => (json as List?) ?? const [],
      ),
      _api.get<Map<String, dynamic>>(
        '/api/game/my-rank',
        fromJson: (json) => Map<String, dynamic>.from(json as Map),
      ),
    ]);

    final listResult = results[0] as ApiResult<List<dynamic>>;
    final rankResult = results[1] as ApiResult<Map<String, dynamic>>;

    final list = _unwrap(listResult, AppL10n.require.leaderboardLoadFailed)
        .map((e) => GameScore.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final myRank = _unwrap(rankResult, AppL10n.require.myRankLoadFailed);
    return (list: list, myRank: myRank);
  }

  static T _unwrap<T>(ApiResult<T> result, String fallback) =>
      result.when(
        success: (data) => data,
        failure: (status, message) =>
            throw Exception(message.isEmpty ? fallback : message),
      );
}
