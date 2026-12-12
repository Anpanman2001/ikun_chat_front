import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';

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
    final muted = context.appColor(AppColorSet.textSecondary);
    return FTile(
      prefix: Icon(data.icon, color: context.appColor(AppColorSet.iconPrimary)),
      title: Text(
        data.label,
        style: context
            .appTypography(AppFontSet.bodySmall)
            .textStyle
            .copyWith(color: muted),
      ),
      subtitle: Text(
        data.value,
        style: context
            .appTypography(AppFontSet.body)
            .textStyle
            .copyWith(color: context.appColor(AppColorSet.textPrimary)),
      ),
      suffix: data.showChevron ? Icon(FIcons.chevronRight, color: muted) : null,
      onPress: onTap,
    );
  }
}
