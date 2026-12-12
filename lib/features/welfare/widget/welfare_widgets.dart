import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';

/// 福利页顶栏：重置入口与抽奖记录入口。
class WelfareTopBar extends StatelessWidget {
  const WelfareTopBar({
    super.key,
    required this.onReset,
    required this.onRecords,
  });

  final VoidCallback onReset;
  final VoidCallback onRecords;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onReset,
          child: Icon(
            Icons.restart_alt,
            size: AppSpacing.xl,
            color: context.appColor(AppColorSet.textSecondary),
          ),
        ),
        GestureDetector(
          onTap: onRecords,
          child: Text(
            l10n.welfareRecordsTitle,
            style: context
                .appTypography(AppFontSet.body)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textPrimary)),
          ),
        ),
      ],
    );
  }
}

/// 福利页品牌标题。
class WelfareLogo extends StatelessWidget {
  const WelfareLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.appColor(AppColorSet.fillPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: RichText(
        text: TextSpan(
          style: context
              .appTypography(AppFontSet.display)
              .textStyle
              .copyWith(
                color: context.appColor(AppColorSet.textPrimary),
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
          children: [
            TextSpan(text: l10n.welfareLogoPrefix),
            TextSpan(
              text: l10n.welfareLogoAccent,
              style: TextStyle(
                color: brand,
                shadows: [
                  Shadow(
                    color: context.appColor(AppColorSet.fillPrimaryStrong),
                    offset: Offset(1, 3),
                    blurRadius: AppSpacing.sm,
                  ),
                ],
              ),
            ),
            TextSpan(text: l10n.welfareLogoSuffix),
          ],
        ),
      ),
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
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: AppSpacing.xxl * 2,
            height: AppSpacing.xxl * 2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusMd),
              ),
              gradient: LinearGradient(
                colors: [
                  context.appColor(AppColorSet.fillPrimarySubtle),
                  context.appColor(AppColorSet.brandWash),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.celebration,
                size: AppSpacing.xxl + AppSpacing.sm,
                color: brand,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context
                      .appTypography(AppFontSet.titleSmall)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.welfareTaskPointsHint,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
                Text(
                  l10n.welfareTaskDeadline,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          AppButton(
            label: claimed
                ? l10n.welfareTaskClaimedShort
                : l10n.welfareClaimTask,
            variant: AppButtonVariant.secondary,
            onPressed: claimed ? null : onClaim,
          ),
        ],
      ),
    );
  }
}
