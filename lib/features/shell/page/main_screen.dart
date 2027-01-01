import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../chat/page/chat_list_screen.dart';
import '../../game/page/game_screen.dart';
import '../../profile/page/profile_screen.dart';
import '../../video/page/video_feed_screen.dart';
import '../controller/shell_controller.dart';
import '../widget/shell_navigation.dart';

/// Shell 是唯一的组合层例外：允许直接依赖各 feature 的页面入口，
/// 业务页面之间仍禁止互相 import，跨页交互统一由 Shell/路由层转发。
///
/// 主页入口：注入 Shell Controller。
class MainScreen extends StatelessWidget {
  final String userId;
  final String userName;
  final int initialTab;

  const MainScreen({
    super.key,
    required this.userId,
    required this.userName,
    this.initialTab = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShellController(initialIndex: initialTab),
      child: MainView(userId: userId, userName: userName),
    );
  }
}

/// 主页视图：只负责页面容器与导航渲染。
class MainView extends StatefulWidget {
  final String userId;
  final String userName;

  const MainView({super.key, required this.userId, required this.userName});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ChatListScreen(userId: widget.userId, userName: widget.userName),
      const GameScreen(),
      const VideoFeedScreen(),
      ProfileScreen(userName: widget.userName, sessionUserId: widget.userId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShellController>();

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: FScaffold(
        childPad: false,
        footer: ShellNavigation(
          data: controller.navigationData,
          onChange: controller.changeTab,
        ),
        child: ColoredBox(
          color: context.appColor(
            controller.state.currentIndex == 1
                ? AppColorSet.gameBackdrop
                : AppColorSet.background,
          ),
          child: IndexedStack(
            index: controller.state.currentIndex,
            children: _pages,
          ),
        ),
      ),
    );
  }
}
