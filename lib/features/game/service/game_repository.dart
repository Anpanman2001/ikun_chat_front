import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_l10n.dart';
import '../../../core/network/api_client.dart';

/// 游戏页数据入口：成绩接口与本地最高分，可注入依赖便于测试。
class GameRepository {
  GameRepository({
    ApiClient? apiClient,
    Future<SharedPreferences> Function()? preferences,
  })  : _api = apiClient ?? ApiClient.instance,
        _preferences = preferences ?? SharedPreferences.getInstance;

  static const String bestScoreKey = 'game_best_score';
  static const String bestMathTimeKey = 'game_math_best_time_ms';

  final ApiClient _api;
  final Future<SharedPreferences> Function() _preferences;

  Future<int> loadBestScore() async {
    final prefs = await _preferences();
    return prefs.getInt(bestScoreKey) ?? 0;
  }

  Future<void> saveBestScore(int score) async {
    final prefs = await _preferences();
    await prefs.setInt(bestScoreKey, score);
  }

  Future<int> loadBestTimeMs() async {
    final prefs = await _preferences();
    return prefs.getInt(bestMathTimeKey) ?? 0;
  }

  Future<void> saveBestTimeMs(int ms) async {
    final prefs = await _preferences();
    await prefs.setInt(bestMathTimeKey, ms);
  }

  Future<void> submitScore(int score) async {
    final result = await _api.post<Map<String, dynamic>>(
      '/api/game/score',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: {'score': score},
    );
    result.when(
      success: (_) => null,
      failure: (status, message) => throw Exception(
        message.isEmpty ? AppL10n.require.gameSubmitFailed : message,
      ),
    );
  }
}
