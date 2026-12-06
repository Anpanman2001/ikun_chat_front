import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../chat/page/chat_screen.dart';
import '../../game/page/game_screen.dart';
import '../../profile/page/profile_screen.dart';
import '../../welfare/page/welfare_screen.dart';
import '../controller/shell_controller.dart';
import '../widget/shell_navigation.dart';

/// 主页入口：注入 Shell Controller。
class MainScreen extends StatelessWidget {
  final String userId;
  final String userName;

  const MainScreen({super.key, required this.userId, required this.userName});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ShellController(),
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
      ChatScreen(userId: widget.userId, userName: widget.userName),
      const GameScreen(),
      WelfareScreen(userName: widget.userName),
      ProfileScreen(userName: widget.userName),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShellController>();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: FScaffold(
        footer: ShellNavigation(
          data: controller.navigationData,
          onChange: controller.changeTab,
        ),
        child: ColoredBox(
          color: context.appColor(AppColorSet.background),
          child: IndexedStack(
            index: controller.state.currentIndex,
            children: _pages,
          ),
        ),
      ),
    );
  }
}
