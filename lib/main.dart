import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'package:chatfront/core/analytics/analytics_events.dart';
import 'package:chatfront/core/analytics/analytics_service.dart';
import 'package:chatfront/core/localization/app_l10n.dart';
import 'package:chatfront/core/notification/notification_service.dart';
import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/core/state/auth_controller.dart';
import 'package:chatfront/features/auth/page/login_screen.dart';
import 'package:chatfront/features/auth/page/register_screen.dart';
import 'package:chatfront/features/auth/service/auth_service.dart';
import 'package:chatfront/features/game/math/page/math_duel_screen.dart';
import 'package:chatfront/features/profile/page/profile_edit_page.dart';
import 'package:chatfront/features/profile/page/profile_favorites_page.dart';
import 'package:chatfront/features/profile/page/profile_history_page.dart';
import 'package:chatfront/features/profile/page/profile_notifications_page.dart';
import 'package:chatfront/features/profile/page/profile_settings_page.dart';
import 'package:chatfront/features/profile/page/profile_works_page.dart';
import 'package:chatfront/features/shell/page/main_screen.dart';
import 'package:chatfront/features/video/page/video_player_screen.dart';
import 'package:chatfront/features/welfare/page/welfare_screen.dart';
import 'package:chatfront/features/welfare/widget/check_in_poster_dialog.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_page_transitions.dart';
import 'package:chatfront/uikit/theme/app_theme_controller.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';

/// 全局导航 key，用于在任何页面收到 401/403 时跳回登录页
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppL10n.setCurrent(lookupAppLocalizations(const Locale('zh')));
  await NotificationService.init();
  await AuthController.instance.initialize();
  AnalyticsService.instance.initialize();
  AnalyticsService.instance.setUser(AuthController.instance.userId);
  AnalyticsService.instance.event(AnalyticsEvents.appOpen);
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

/// 冷启动海报弹窗：仅作为每日签到页入口，不在弹窗内完成签到。
Future<void> _showCheckInPoster(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierColor: context
        .appColor(AppColorSet.textPrimary)
        .withValues(alpha: _Constants.posterScrimAlpha),
    builder: (_) => CheckInPosterDialog(
      onEntry: () {
        Navigator.of(context).pop();
        navigatorKey.currentState?.pushNamed(
          AppRoutes.welfare,
          arguments: WelfareRouteArgs(userName: AuthService.userName ?? ''),
        );
      },
      onClose: () => Navigator.of(context).pop(),
    ),
  );
}

Route<dynamic> _invalidArgsRoute(RouteSettings settings) =>
    MaterialPageRoute(settings: settings, builder: (_) => const LoginScreen());

Route<dynamic> _profileSecondaryRoute(
  RouteSettings settings,
  Widget Function(ProfileRouteArgs args) builder,
) {
  final args = settings.arguments;
  if (args is! ProfileRouteArgs ||
      args.userId.isEmpty ||
      args.userName.isEmpty) {
    return _invalidArgsRoute(settings);
  }
  return MaterialPageRoute(settings: settings, builder: (_) => builder(args));
}

/// 统一主题：注册全局「从右往左」页面转场。
ThemeData _appTheme(Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: AppSlidePageTransitionsBuilder(),
        TargetPlatform.iOS: AppSlidePageTransitionsBuilder(),
        TargetPlatform.linux: AppSlidePageTransitionsBuilder(),
        TargetPlatform.macOS: AppSlidePageTransitionsBuilder(),
        TargetPlatform.windows: AppSlidePageTransitionsBuilder(),
        TargetPlatform.fuchsia: AppSlidePageTransitionsBuilder(),
      },
    ),
  );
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
      final args = settings.arguments;
      if (args is! MainRouteArgs ||
          args.userId.isEmpty ||
          args.userName.isEmpty ||
          args.initialTab < 0 ||
          args.initialTab > 3) {
        return _invalidArgsRoute(settings);
      }
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => MainScreen(
          userId: args.userId,
          userName: args.userName,
          initialTab: args.initialTab,
        ),
      );
    case AppRoutes.welfare:
      final args = settings.arguments;
      if (args is! WelfareRouteArgs || args.userName.isEmpty) {
        return _invalidArgsRoute(settings);
      }
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => WelfareScreen(userName: args.userName),
      );
    case AppRoutes.videoPlayer:
      final args = settings.arguments;
      if (args is! VideoPlayerRouteArgs) {
        return _invalidArgsRoute(settings);
      }
      return MaterialPageRoute(
        settings: settings,
        builder: (_) =>
            VideoPlayerScreen(video: args.video, related: args.related),
      );
    case AppRoutes.profileWorks:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileWorksPage(args: args),
      );
    case AppRoutes.profileFavorites:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileFavoritesPage(args: args),
      );
    case AppRoutes.profileHistory:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileHistoryPage(args: args),
      );
    case AppRoutes.profileNotifications:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileNotificationsPage(args: args),
      );
    case AppRoutes.profileSettings:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileSettingsPage(args: args),
      );
    case AppRoutes.profileEdit:
      return _profileSecondaryRoute(
        settings,
        (args) => ProfileEditPage(args: args),
      );
    case AppRoutes.mathDuel:
      final args = settings.arguments;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => MathDuelScreen(
          args: args is MathDuelRouteArgs ? args : const MathDuelRouteArgs(),
        ),
      );
    default:
      return null;
  }
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: AuthController.instance),
        ChangeNotifierProvider(create: (_) => AppThemeController()),
      ],
      child: const _ThemedApp(),
    );
  }
}

class _ThemedApp extends StatelessWidget {
  const _ThemedApp();

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<AppThemeController>();
    final isDark = themeController.darkMode;

    return AppThemeScope(
      theme: themeController.theme,
      child: MaterialApp(
        title: 'ikun',
        navigatorKey: navigatorKey,
        navigatorObservers: AnalyticsService.instance.navigatorObservers,
        debugShowCheckedModeBanner: false,
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: _appTheme(Brightness.light),
        darkTheme: _appTheme(Brightness.dark),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          AppL10n.setCurrent(AppLocalizations.of(context));
          return FTheme(
            data: isDark
                ? FThemes.violet.dark.touch
                : FThemes.violet.light.touch,
            child: FToaster(child: child!),
          );
        },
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

    // initState 期间仍处于首帧 build 阶段，必须等首帧结束再导航，
    // 否则会触发 "setState() called during build" 与 navigator._debugLocked 断言。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (isValid) {
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.main,
          arguments: MainRouteArgs(
            userId: AuthService.userId ?? '',
            userName: AuthService.userName ?? '',
          ),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final nav = navigatorKey.currentState;
          if (nav == null) return;
          _showCheckInPoster(nav.context);
        });
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const FCircularProgress(),
            const SizedBox(height: _Constants.progressGap),
            Text(l10n.commonLoading),
          ],
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const double progressGap = 16;
  static const double posterScrimAlpha = 0.6;
}
