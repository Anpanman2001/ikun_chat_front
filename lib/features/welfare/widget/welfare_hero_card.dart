import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 福利页顶部连签卡片：连签文案、今日机会与 7 天进度。
class WelfareHeroCard extends StatelessWidget {
  const WelfareHeroCard({
    super.key,
    required this.streak,
    required this.hasScratchedToday,
  });

  final int streak;
  final bool hasScratchedToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final primary = context.appColor(AppColorSet.fillPrimary);
    final completed = streak >= _Constants.streakTarget;
    final remaining = completed ? 0 : _Constants.streakTarget - streak;

    return Container(
      height: _Constants.cardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.fillPrimary),
            context.appColor(AppColorSet.fillPrimaryStrong),
          ],
        ),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: _Constants.shadowAlpha),
            blurRadius: AppSpacing.xl,
            offset: const Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: _Constants.decorLeft,
            top: 0,
            child: _DecorCircle(
              size: _Constants.decorSize,
              opacity: _Constants.decorAlpha,
            ),
          ),
          Positioned(
            left: _Constants.decorLeft + AppSpacing.xxl,
            top: _Constants.decorSize,
            child: _DecorCircle(
              size: _Constants.decorSmallSize,
              opacity: _Constants.decorSmallAlpha,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: _Constants.tagHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: onPrimary.withValues(alpha: _Constants.tagAlpha),
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusPill),
                      ),
                    ),
                    child: Center(
                      widthFactor: _Constants.tagWidthFactor,
                      child: Text(
                        l10n.welfareHeroTag,
                        style: context
                            .appTypography(AppFontSet.overline)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontSize: _Constants.tagFontSize,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0,
                            ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (completed)
                  Text(
                    l10n.welfareStreakCompleted,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .appTypography(AppFontSet.title)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  )
                else ...[
                  Text(
                    l10n.welfareHeroTitleLine1(remaining),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .appTypography(AppFontSet.title)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    l10n.welfareHeroTitleLine2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .appTypography(AppFontSet.title)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  hasScratchedToday
                      ? l10n.welfareHeroTodayUsed
                      : l10n.welfareTodayAvailable,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(color: onPrimary.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (
                      var day = 1;
                      day <= _Constants.streakTarget;
                      day++
                    ) ...[
                      if (day > 1) const SizedBox(width: AppSpacing.md),
                      _StreakDot(day: day, streak: streak),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context
            .appColor(AppColorSet.textOnPrimary)
            .withValues(alpha: opacity),
      ),
    );
  }
}

class _StreakDot extends StatelessWidget {
  const _StreakDot({required this.day, required this.streak});

  final int day;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final primary = context.appColor(AppColorSet.fillPrimary);
    final done = day <= streak;
    final highlight =
        !done && day == streak + 1 && streak < _Constants.streakTarget;
    final background = done
        ? onPrimary
        : highlight
        ? context.appColor(AppColorSet.warning)
        : onPrimary.withValues(alpha: _Constants.futureDotAlpha);
    final color = done
        ? primary
        : onPrimary.withValues(
            alpha: highlight ? 1 : _Constants.futureNumAlpha,
          );

    return Container(
      width: _Constants.dotSize,
      height: _Constants.dotSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: background,
        border: highlight
            ? Border.all(
                color: context.appColor(AppColorSet.gold),
                width: _Constants.dotBorderWidth,
              )
            : null,
      ),
      child: Text(
        '$day',
        style: context
            .appTypography(AppFontSet.overline)
            .textStyle
            .copyWith(
              color: color,
              fontSize: _Constants.dotFontSize,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
      ),
    );
  }
}

abstract class _Constants {
  static const int streakTarget = 7;
  static const double cardHeight = 180;
  static const double shadowAlpha = 0.25;
  static const double decorLeft = 220;
  static const double decorSize = 110;
  static const double decorSmallSize = 60;
  static const double decorAlpha = 0.1;
  static const double decorSmallAlpha = 0.08;
  static const double tagHeight = 22;
  static const double tagWidthFactor = 1;
  static const double tagAlpha = 0.18;
  static const double tagFontSize = 10;
  static const double dotSize = 22;
  static const double dotFontSize = 10;
  static const double dotBorderWidth = 2;
  static const double futureDotAlpha = 0.18;
  static const double futureNumAlpha = 0.85;
}
