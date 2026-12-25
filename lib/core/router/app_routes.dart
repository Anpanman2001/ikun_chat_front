/// 应用路由名集中定义，避免页面里散落硬编码路由。
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String welfare = '/welfare';
  static const String videoFeed = '/video-feed';
  static const String videoPlayer = '/video-player';
  static const String profileWorks = '/profile-works';
  static const String profileFavorites = '/profile-favorites';
  static const String profileHistory = '/profile-history';
  static const String profileNotifications = '/profile-notifications';
  static const String profileSettings = '/profile-settings';
  static const String profileEdit = '/profile-edit';
  static const String mathDuel = '/math-duel';
}

/// 主页参数，供命名路由传递。
class MainRouteArgs {
  const MainRouteArgs({
    required this.userId,
    required this.userName,
    this.initialTab = 0,
  });

  final String userId;
  final String userName;
  final int initialTab;
}

/// 福利二级页参数。
class WelfareRouteArgs {
  const WelfareRouteArgs({required this.userName});

  final String userName;
}

/// 个人中心二级页参数。
class ProfileRouteArgs {
  const ProfileRouteArgs({required this.userId, required this.userName});

  final String userId;
  final String userName;
}

/// 算术对决参数：不传目标即为智能对手竞速，传入目标用时即为异步 PK。
class MathDuelRouteArgs {
  const MathDuelRouteArgs({
    this.targetTimeMs = 0,
    this.targetNickname = '',
  });

  final int targetTimeMs;
  final String targetNickname;

  bool get isAsyncPk => targetTimeMs > 0;
}
