import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_card.dart';

/// 福利页提示气泡展示数据，由 Controller 生成。
class WelfareTipBubbleData {
  const WelfareTipBubbleData({
    required this.streak,
    required this.hasScratchedToday,
  });

  final int streak;
  final bool hasScratchedToday;
}

/// 纯展示组件：连续抽奖提示与今日机会。
class WelfareTipBubble extends StatelessWidget {
  const WelfareTipBubble({super.key, required this.data});

  final WelfareTipBubbleData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Text(
            data.streak >= _Constants.streakTarget
                ? l10n.welfareStreakCompleted
                : l10n.welfareStreakHint(_Constants.streakTarget - data.streak),
            style: context
                .appTypography(AppFontSet.body)
                .textStyle
                .copyWith(
                  color: context.appColor(AppColorSet.fillPrimary),
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            data.hasScratchedToday
                ? l10n.welfareTodayUsed
                : l10n.welfareTodayAvailable,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const int streakTarget = 7;
}
