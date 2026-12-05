import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'core/router/app_routes.dart';
import 'core/state/auth_controller.dart';
import 'core/notification/notification_service.dart';
import 'features/auth/service/auth_service.dart';
import 'features/auth/page/login_screen.dart';
import 'features/auth/page/register_screen.dart';
import 'features/shell/page/main_screen.dart';

/// 全局导航 key，用于在任何页面收到 401/403 时跳回登录页
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await AuthController.instance.initialize();
  AuthService.onSessionExpired = _navigateToLogin;
  runApp(const ChatApp());
}

void _navigateToLogin() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  });
}

Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.login:
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const LoginScreen(),
      );
    case AppRoutes.register:
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const RegisterScreen(),
      );
    case AppRoutes.main:
      final args = settings.arguments as MainRouteArgs;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) =>
            MainScreen(userId: args.userId, userName: args.userName),
      );
    default:
      return null;
  }
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: AuthController.instance,
      child: MaterialApp(
        title: 'ikun',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        builder: (context, child) => FTheme(
          data: FThemes.blue.light.touch,
          child: FToaster(child: child!),
        ),
        home: const SplashGate(),
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }
}

/// 启动入口：检查登录状态后决定进入主页还是登录页
class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthController>();
    final isValid = auth.isLoggedIn && await auth.validateSession();

    if (!mounted) return;

    if (isValid) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.main,
        arguments: MainRouteArgs(
          userId: AuthService.userId!,
          userName: AuthService.userName!,
        ),
      );
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const FScaffold(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [FCircularProgress(), SizedBox(height: 16), Text('加载中...')],
        ),
      ),
    );
  }
}
