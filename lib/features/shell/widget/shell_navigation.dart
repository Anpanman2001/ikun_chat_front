import 'package:flutter/material.dart';

import '../../../uikit/widgets/app_tab_bar.dart';

/// 底部导航展示数据，由 Controller 生成。
class ShellNavigationData {
  const ShellNavigationData({required this.index, required this.items});

  final int index;
  final List<ShellNavigationItemData> items;

  bool get dark => index == 1;
}

class ShellNavigationItemData {
  const ShellNavigationItemData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// 纯展示组件：底部导航。
class ShellNavigation extends StatelessWidget {
  const ShellNavigation({
    super.key,
    required this.data,
    required this.onChange,
  });

  final ShellNavigationData data;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    return AppTabBar(
      index: data.index,
      dark: data.dark,
      items: [
        for (var i = 0; i < data.items.length; i++)
          AppTabItem(
            icon: data.items[i].icon,
            label: data.items[i].label,
            showDot: i == 0,
          ),
      ],
      onTap: onChange,
    );
  }
}
