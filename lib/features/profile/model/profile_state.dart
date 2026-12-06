import '../../../models/user_model.dart';

/// 资料页完整状态。Controller 只持有一个 state，通过 copyWith 产生新值。
class ProfileState {
  const ProfileState({
    this.profile,
    this.bestScore = 0,
    this.rank = 0,
    this.unreadNotifications = 0,
    this.loading = true,
    this.loggingOut = false,
    this.errorMessage,
    this.notice,
    this.actionError,
  });

  final UserModel? profile;
  final int bestScore;
  final int rank;
  final int unreadNotifications;
  final bool loading;
  final bool loggingOut;

  /// 页面级加载失败，由 ErrorState 展示。
  final String? errorMessage;

  /// 一次性成功提示，由 view 展示后调用 clearNotice。
  final String? notice;

  /// 一次性操作失败提示，由 view 展示后调用 clearActionError。
  final String? actionError;

  ProfileState copyWith({
    UserModel? profile,
    int? bestScore,
    int? rank,
    int? unreadNotifications,
    bool? loading,
    bool? loggingOut,
    String? errorMessage,
    String? notice,
    String? actionError,
    bool clearError = false,
    bool clearNotice = false,
    bool clearActionError = false,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      bestScore: bestScore ?? this.bestScore,
      rank: rank ?? this.rank,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      loading: loading ?? this.loading,
      loggingOut: loggingOut ?? this.loggingOut,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      notice: clearNotice ? null : (notice ?? this.notice),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
