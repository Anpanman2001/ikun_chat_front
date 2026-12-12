import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// 底部导航展示数据，由 Controller 生成。
class ShellNavigationData {
  const ShellNavigationData({required this.index, required this.items});

  final int index;
  final List<ShellNavigationItemData> items;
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
    return FBottomNavigationBar(
      index: data.index,
      onChange: onChange,
      children: data.items
          .map(
            (item) => FBottomNavigationBarItem(
              icon: Icon(item.icon),
              label: Text(item.label),
            ),
          )
          .toList(),
    );
  }
}
