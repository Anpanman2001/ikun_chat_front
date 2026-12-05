import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// 可点击的资料行类型，由 Controller 决定，view 只负责映射事件。
enum ProfileRowKind { nickname, username }

/// 资料行的展示数据，由 Controller 生成。
class ProfileRowData {
  const ProfileRowData({
    required this.kind,
    required this.icon,
    required this.label,
    required this.value,
    this.showChevron = false,
  });

  final ProfileRowKind kind;
  final IconData icon;
  final String label;
  final String value;
  final bool showChevron;
}

/// 纯展示组件：不读 Provider、不做业务判断。
class ProfileRow extends StatelessWidget {
  const ProfileRow({super.key, required this.data, this.onTap});

  final ProfileRowData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);

    return FTile(
      prefix: Icon(data.icon),
      title: Text(
        data.label,
        style: TextStyle(color: theme.colors.mutedForeground, fontSize: 14),
      ),
      subtitle: Text(data.value, style: const TextStyle(fontSize: 16)),
      suffix: data.showChevron
          ? Icon(FIcons.chevronRight, color: theme.colors.mutedForeground)
          : null,
      onPress: onTap,
    );
  }
}
