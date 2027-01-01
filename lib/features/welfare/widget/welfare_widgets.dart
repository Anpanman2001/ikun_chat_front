import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 福利页顶栏：返回、页面标题与抽奖记录入口。
class WelfareHeader extends StatelessWidget {
  const WelfareHeader({
    super.key,
    required this.onBack,
    required this.onRecords,
  });

  final VoidCallback onBack;
  final VoidCallback onRecords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: _Constants.headerHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        border: Border(
          bottom: BorderSide(
            color: context.appColor(AppColorSet.border),
            width: context.appShape(AppShapeSet.borderWidthThin),
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Icon(
                AppIcons.chevronLeft,
                size: AppSpacing.xl,
                color: context.appColor(AppColorSet.textPrimary),
              ),
            ),
          ),
          Expanded(
            child: Text(
              l10n.welfarePageTitle,
              style: context
                  .appTypography(AppFontSet.titleLarge)
                  .textStyle
                  .copyWith(
                    fontSize: _Constants.titleFontSize,
                    fontWeight: FontWeight.w700,
                    color: context.appColor(AppColorSet.textPrimary),
                  ),
            ),
          ),
          GestureDetector(
            onTap: onRecords,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Text(
                l10n.welfareRecordsTitle,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(
                      fontSize: _Constants.actionFontSize,
                      fontWeight: FontWeight.w600,
                      color: context.appColor(AppColorSet.fillPrimary),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 福利页区块标题：紫色强调条 + 标题 + 可选右侧入口。
class WelfareSectionHeading extends StatelessWidget {
  const WelfareSectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: _Constants.accentWidth,
          height: _Constants.accentHeight,
          decoration: BoxDecoration(
            color: context.appColor(AppColorSet.fillPrimary),
            borderRadius: BorderRadius.circular(_Constants.accentRadius),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            title,
            style: context
                .appTypography(AppFontSet.titleSmall)
                .textStyle
                .copyWith(
                  fontSize: _Constants.headingFontSize,
                  fontWeight: FontWeight.w700,
                  color: context.appColor(AppColorSet.textPrimary),
                ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// 任务卡片。
class WelfareTaskCard extends StatelessWidget {
  const WelfareTaskCard({
    super.key,
    required this.title,
    this.claimed = false,
    this.onClaim,
  });

  final String title;
  final bool claimed;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.appColor(AppColorSet.fillPrimary);
    return Container(
      height: _Constants.taskHeight,
      padding: const EdgeInsets.symmetric(horizontal: _Constants.taskPadding),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusLg),
        ),
        border: Border.all(
          color: context.appColor(AppColorSet.border),
          width: context.appShape(AppShapeSet.borderWidthThin),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: _Constants.taskIconSize,
            height: _Constants.taskIconSize,
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.fillPrimarySubtle),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.celebration,
              size: _Constants.taskIconGlyphSize,
              color: brand,
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.appColor(AppColorSet.textPrimary),
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.welfareTaskSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _TaskActionButton(claimed: claimed, onTap: onClaim),
        ],
      ),
    );
  }
}

class _TaskActionButton extends StatelessWidget {
  const _TaskActionButton({required this.claimed, this.onTap});

  final bool claimed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shape = BorderRadius.circular(
      context.appShape(AppShapeSet.radiusPill),
    );
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: shape,
      child: InkWell(
        onTap: claimed ? null : onTap,
        borderRadius: shape,
        child: Container(
          width: _Constants.taskButtonWidth,
          height: _Constants.taskButtonHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: claimed
                ? context.appColor(AppColorSet.fillPrimarySubtle)
                : context.appColor(AppColorSet.fillPrimary),
            borderRadius: shape,
          ),
          child: Text(
            claimed ? l10n.welfareTaskClaimedShort : l10n.welfareTaskGo,
            maxLines: 1,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  fontWeight: FontWeight.w600,
                  color: claimed
                      ? context.appColor(AppColorSet.fillPrimary)
                      : context.appColor(AppColorSet.textOnPrimary),
                ),
          ),
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const double headerHeight = 56;
  static const double titleFontSize = 18;
  static const double actionFontSize = 13;
  static const double accentWidth = 4;
  static const double accentHeight = 14;
  static const double accentRadius = 2;
  static const double headingFontSize = 15;
  static const double taskHeight = 64;
  static const double taskPadding = 14;
  static const double taskIconSize = 32;
  static const double taskIconGlyphSize = 16;
  static const double taskButtonWidth = 64;
  static const double taskButtonHeight = 28;
}
