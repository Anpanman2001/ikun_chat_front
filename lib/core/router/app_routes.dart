/// 应用路由名集中定义，避免页面里散落硬编码路由。
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
}

/// 主页参数，供命名路由传递。
class MainRouteArgs {
  const MainRouteArgs({required this.userId, required this.userName});

  final String userId;
  final String userName;
}
