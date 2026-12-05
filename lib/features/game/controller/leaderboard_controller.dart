import 'package:flutter/foundation.dart';

import '../../../core/localization/app_l10n.dart';
import '../model/leaderboard_state.dart';
import '../service/leaderboard_repository.dart';
import '../widget/leaderboard_row.dart';

/// 排行榜 Controller：持有 State、调用 Repository、输出 ViewModel。
class LeaderboardController extends ChangeNotifier {
  LeaderboardController({LeaderboardRepository? repository})
    : _repository = repository ?? LeaderboardRepository() {
    load();
  }

  final LeaderboardRepository _repository;
  bool _disposed = false;

  LeaderboardState _state = const LeaderboardState();
  LeaderboardState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<LeaderboardRowData> get rows =>
      (_state.list ?? const []).map((e) => e.toRowData()).toList();

  String? get myRankText {
    final rank = _state.myRank;
    if (rank == null) return null;
    return AppL10n.require.leaderboardMyRank(
      '${rank['rank']}',
      '${rank['score']}',
    );
  }

  Future<void> load() async {
    _state = _state.copyWith(loading: true, clearError: true);
    notifyListeners();

    try {
      final result = await _repository.load();
      if (_disposed) return;
      _state = _state.copyWith(
        list: result.list,
        myRank: result.myRank,
        loading: false,
      );
    } catch (e) {
      debugPrint('加载排行榜失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(loading: false, errorMessage: e.toString());
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
