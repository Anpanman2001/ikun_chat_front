/// 福利刮卡页完整状态。
class WelfareState {
  const WelfareState({
    this.loading = true,
    this.hasScratchedToday = false,
    this.settling = false,
    this.todayPrize = '',
    this.todayCoin = '5',
    this.streak = 0,
    this.lastScratchDate,
    this.records = const [],
    this.pendingPrize = '',
    this.pendingIcon = '🎁',
    this.prizeIcon = '🎁',
    this.pendingCoin = '5',
    this.progress = 0,
    this.prizeWon = false,
    this.resetRequested = false,
    this.notice,
    this.actionError,
  });

  final bool loading;
  final bool hasScratchedToday;
  final bool settling;
  final String todayPrize;
  final String todayCoin;
  final int streak;
  final String? lastScratchDate;
  final List<Map<String, dynamic>> records;
  final String pendingPrize;
  final String pendingIcon;
  final String prizeIcon;
  final String pendingCoin;
  final double progress;
  final bool prizeWon;
  final bool resetRequested;
  final String? notice;
  final String? actionError;

  WelfareState copyWith({
    bool? loading,
    bool? hasScratchedToday,
    bool? settling,
    String? todayPrize,
    String? todayCoin,
    int? streak,
    String? lastScratchDate,
    List<Map<String, dynamic>>? records,
    String? pendingPrize,
    String? pendingIcon,
    String? prizeIcon,
    String? pendingCoin,
    double? progress,
    bool? prizeWon,
    bool? resetRequested,
    String? notice,
    String? actionError,
    bool clearLastScratchDate = false,
    bool clearNotice = false,
    bool clearActionError = false,
  }) {
    return WelfareState(
      loading: loading ?? this.loading,
      hasScratchedToday: hasScratchedToday ?? this.hasScratchedToday,
      settling: settling ?? this.settling,
      todayPrize: todayPrize ?? this.todayPrize,
      todayCoin: todayCoin ?? this.todayCoin,
      streak: streak ?? this.streak,
      lastScratchDate: clearLastScratchDate
          ? null
          : (lastScratchDate ?? this.lastScratchDate),
      records: records ?? this.records,
      pendingPrize: pendingPrize ?? this.pendingPrize,
      pendingIcon: pendingIcon ?? this.pendingIcon,
      prizeIcon: prizeIcon ?? this.prizeIcon,
      pendingCoin: pendingCoin ?? this.pendingCoin,
      progress: progress ?? this.progress,
      prizeWon: prizeWon ?? this.prizeWon,
      resetRequested: resetRequested ?? this.resetRequested,
      notice: clearNotice ? null : (notice ?? this.notice),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
