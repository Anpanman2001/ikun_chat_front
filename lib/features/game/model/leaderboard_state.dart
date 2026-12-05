import '../../../models/game_score.dart';

/// 排行榜弹窗完整状态。
class LeaderboardState {
  const LeaderboardState({
    this.list,
    this.myRank,
    this.loading = true,
    this.errorMessage,
  });

  final List<GameScore>? list;
  final Map<String, dynamic>? myRank;
  final bool loading;
  final String? errorMessage;

  bool get empty => list == null || list!.isEmpty;

  LeaderboardState copyWith({
    List<GameScore>? list,
    Map<String, dynamic>? myRank,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeaderboardState(
      list: list ?? this.list,
      myRank: myRank ?? this.myRank,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
