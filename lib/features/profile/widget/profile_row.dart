import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

/// 个人资料行组件。
class ProfileRow extends StatelessWidget {
  const ProfileRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);

    return FTile(
      prefix: Icon(icon),
      title: Text(
        label,
        style: TextStyle(color: theme.colors.mutedForeground, fontSize: 14),
      ),
      subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      suffix: trailing,
      onPress: onTap,
    );
  }
}
