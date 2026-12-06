import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 奖品预览展示数据，由 Controller 生成。
class WelfarePrizePreviewData {
  const WelfarePrizePreviewData({required this.amounts});

  final List<String> amounts;
}

/// 纯展示组件：横向奖品预览列表。
class WelfarePrizePreview extends StatelessWidget {
  const WelfarePrizePreview({super.key, required this.data});

  final WelfarePrizePreviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = context.appColor(AppColorSet.fillPrimary);
    return SizedBox(
      height: AppSpacing.xl * 3 + AppSpacing.md,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: data.amounts.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) => Container(
          width: AppSpacing.xxl * 3 + AppSpacing.md,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: context.appColor(AppColorSet.surface),
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusMd),
            ),
            boxShadow: [
              BoxShadow(
                color: context.appColor(AppColorSet.shadow),
                blurRadius: AppSpacing.sm,
                offset: Offset(0, AppSpacing.xs),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.welfareSubsidyLabel,
                style: context
                    .appTypography(AppFontSet.caption)
                    .textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.textSecondary),
                    ),
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    l10n.welfarePrizeAmount(data.amounts[i]),
                    style: context
                        .appTypography(AppFontSet.titleSmall)
                        .textStyle
                        .copyWith(color: primary, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: AppSpacing.xs / 2),
                  Icon(Icons.bolt, size: AppSpacing.lg, color: primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
