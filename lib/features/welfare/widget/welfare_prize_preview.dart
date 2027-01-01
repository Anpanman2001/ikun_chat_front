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

/// 纯展示组件：2×2 奖品预览卡片。
class WelfarePrizePreview extends StatelessWidget {
  const WelfarePrizePreview({super.key, required this.data});

  final WelfarePrizePreviewData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < _Constants.rowCount; row++) ...[
          if (row > 0) const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _PrizeCard(amount: data.amounts[row * 2])),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _PrizeCard(amount: data.amounts[row * 2 + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _PrizeCard extends StatelessWidget {
  const _PrizeCard({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = context.appColor(AppColorSet.fillPrimary);
    return Container(
      height: _Constants.cardHeight,
      padding: const EdgeInsets.symmetric(horizontal: _Constants.cardPadding),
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
            width: _Constants.iconSize,
            height: _Constants.iconSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.fillPrimarySubtle),
              shape: BoxShape.circle,
            ),
            child: Text(
              l10n.welfareSubsidyGlyph,
              style: context
                  .appTypography(AppFontSet.bodySmall)
                  .textStyle
                  .copyWith(fontWeight: FontWeight.w700, color: primary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.welfareSubsidyLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
                const SizedBox(height: AppSpacing.xs / 2),
                Text(
                  l10n.welfarePrizeAmount(amount),
                  maxLines: 1,
                  style: context
                      .appTypography(AppFontSet.titleSmall)
                      .textStyle
                      .copyWith(
                        fontSize: _Constants.amountFontSize,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const int rowCount = 2;
  static const double cardHeight = 70;
  static const double cardPadding = 14;
  static const double iconSize = 36;
  static const double amountFontSize = 18;
}
