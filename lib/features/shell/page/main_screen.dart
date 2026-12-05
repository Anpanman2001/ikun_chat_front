import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../chat/page/chat_screen.dart';
import '../../game/page/game_screen.dart';
import '../../profile/page/profile_screen.dart';
import '../../welfare/page/welfare_screen.dart';
import '../controller/shell_controller.dart';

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

/// 主页视图：负责页面容器与导航渲染，选中项由 Controller 管理。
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
        footer: FBottomNavigationBar(
          index: controller.currentIndex,
          onChange: controller.changeTab,
          children: const [
            FBottomNavigationBarItem(
              icon: Icon(FIcons.messagesSquare),
              label: Text('聊天'),
            ),
            FBottomNavigationBarItem(
              icon: Icon(FIcons.gamepad2),
              label: Text('游戏'),
            ),
            FBottomNavigationBarItem(
              icon: Icon(Icons.card_giftcard),
              label: Text('福利'),
            ),
            FBottomNavigationBarItem(
              icon: Icon(FIcons.user),
              label: Text('我的'),
            ),
          ],
        ),
        child: IndexedStack(
          index: controller.currentIndex,
          children: _pages,
        ),
      ),
    );
  }
}
