import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import 'welfare_coin.dart';

/// 中奖弹窗展示数据，由 Controller 生成。
class WelfarePrizeDialogData {
  const WelfarePrizeDialogData({
    required this.coin,
    required this.prize,
    required this.streak,
  });

  final String coin;
  final String prize;
  final int streak;
}

/// 纯展示组件：中奖弹窗。
class WelfarePrizeDialog extends StatelessWidget {
  const WelfarePrizeDialog({super.key, required this.data});

  final WelfarePrizeDialogData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = context.appColor(AppColorSet.textSecondary);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusCard),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(
                    Icons.close,
                    size: AppSpacing.xl,
                    color: secondary,
                  ),
                ),
              ),
              WelfareCoin(
                number: data.coin,
                size: AppSpacing.xxl * 3 + AppSpacing.md,
                showConfetti: true,
              ),
              SizedBox(height: AppSpacing.xl),
              Text(
                l10n.welfarePrizeWonTitle,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(color: secondary),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                data.prize,
                style: context
                    .appTypography(AppFontSet.title)
                    .textStyle
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.md),
              Text.rich(
                TextSpan(
                  text: '${l10n.welfarePointsHint} ',
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(color: secondary),
                  children: [
                    TextSpan(
                      text: l10n.welfareViewPrizes,
                      style: TextStyle(
                        color: context.appColor(AppColorSet.fillPrimary),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg),
              Text(
                data.streak >= _Constants.streakTarget
                    ? l10n.welfareStreakCompleted
                    : l10n.welfareStreakHint(
                        _Constants.streakTarget - data.streak,
                      ),
                style: context
                    .appTypography(AppFontSet.caption)
                    .textStyle
                    .copyWith(color: secondary),
              ),
              SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.welfareShareJoy,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const int streakTarget = 7;
}
