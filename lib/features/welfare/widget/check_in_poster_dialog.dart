import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 登录后每日签到海报弹窗：仅作为入口，点击海报跳转每日签到页。
class CheckInPosterDialog extends StatelessWidget {
  const CheckInPosterDialog({
    super.key,
    required this.onEntry,
    required this.onClose,
  });

  final VoidCallback onEntry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final primary = context.appColor(AppColorSet.fillPrimary);
    final warning = context.appColor(AppColorSet.warning);
    final gold = context.appColor(AppColorSet.gold);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onEntry,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: _Constants.posterWidth,
            height: _Constants.posterHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: const Alignment(0.7, 1),
                colors: [
                  primary,
                  context.appColor(AppColorSet.fillPrimaryStrong),
                ],
              ),
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusXl),
              ),
              boxShadow: [
                BoxShadow(
                  color: context
                      .appColor(AppColorSet.textPrimary)
                      .withValues(alpha: _Constants.posterShadowAlpha),
                  blurRadius: AppSpacing.xxl,
                  offset: Offset(0, AppSpacing.md),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                _DecorCircle(
                  left: _Constants.decor1Left,
                  top: _Constants.decor1Top,
                  size: _Constants.decor1Size,
                  color: onPrimary.withValues(alpha: _Constants.decor1Alpha),
                ),
                _DecorCircle(
                  left: _Constants.decor2Left,
                  top: _Constants.decor2Top,
                  size: _Constants.decor2Size,
                  color: onPrimary.withValues(alpha: _Constants.decor2Alpha),
                ),
                _DecorCircle(
                  left: _Constants.decor3Left,
                  top: _Constants.decor3Top,
                  size: _Constants.decor3Size,
                  color: onPrimary.withValues(alpha: _Constants.decor3Alpha),
                ),
                Positioned(
                  left: _Constants.tagLeft,
                  top: _Constants.tagTop,
                  width: _Constants.tagWidth,
                  height: _Constants.tagHeight,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: onPrimary.withValues(alpha: _Constants.tagAlpha),
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusMd),
                      ),
                    ),
                    child: Text(
                      l10n.welfarePosterTag,
                      style: context
                          .appTypography(AppFontSet.overline)
                          .textStyle
                          .copyWith(
                            fontSize: _Constants.tagFontSize,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0,
                            color: onPrimary,
                          ),
                    ),
                  ),
                ),
                Positioned(
                  left: _Constants.calendarLeft,
                  top: _Constants.calendarTop,
                  width: _Constants.calendarWidth,
                  height: _Constants.calendarHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      context.appShape(AppShapeSet.radiusLg),
                    ),
                    child: Container(
                      color: context.appColor(AppColorSet.surface),
                      child: Column(
                        children: [
                          Container(
                            height: _Constants.calendarHeaderHeight,
                            color: primary.withValues(
                              alpha: _Constants.calendarHeaderAlpha,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                l10n.welfarePosterCalendarGlyph,
                                style: context
                                    .appTypography(AppFontSet.display)
                                    .textStyle
                                    .copyWith(
                                      fontSize:
                                          _Constants.calendarGlyphFontSize,
                                      fontWeight: FontWeight.w800,
                                      height: 1,
                                      color: primary,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (final left in _Constants.calendarRingLefts)
                  Positioned(
                    left: left,
                    top: _Constants.calendarRingTop,
                    width: _Constants.calendarRingWidth,
                    height: _Constants.calendarRingHeight,
                    child: Container(
                      decoration: BoxDecoration(
                        color: warning,
                        borderRadius: BorderRadius.circular(
                          _Constants.calendarRingRadius,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: _Constants.coinBigLeft,
                  top: _Constants.coinBigTop,
                  width: _Constants.coinBigSize,
                  height: _Constants.coinBigSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: warning,
                        ),
                      ),
                      Container(
                        width: _Constants.coinBigRingSize,
                        height: _Constants.coinBigRingSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: gold,
                            width: _Constants.coinBigRingWidth,
                          ),
                        ),
                      ),
                      _CenteredText(
                        text: l10n.welfarePosterCoinAmount,
                        fontSize: _Constants.coinBigFontSize,
                        fontWeight: FontWeight.w800,
                        color: onPrimary,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: _Constants.coinSmallLeft,
                  top: _Constants.coinSmallTop,
                  width: _Constants.coinSmallSize,
                  height: _Constants.coinSmallSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: gold,
                        ),
                      ),
                      Container(
                        width: _Constants.coinSmallRingSize,
                        height: _Constants.coinSmallRingSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: onPrimary.withValues(
                              alpha: _Constants.coinSmallRingAlpha,
                            ),
                            width: _Constants.coinSmallRingWidth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final sparkle in _Constants.sparkles)
                  Positioned(
                    left: sparkle.left,
                    top: sparkle.top,
                    child: _Sparkle(
                      size: sparkle.size,
                      thickness: _Constants.sparkleThickness,
                      color: gold,
                    ),
                  ),
                Positioned(
                  left: _Constants.textLeft,
                  top: _Constants.titleTop,
                  width: _Constants.textWidth,
                  height: _Constants.titleHeight,
                  child: Center(
                    child: Text(
                      l10n.welfarePageTitle,
                      style: context
                          .appTypography(AppFontSet.display)
                          .textStyle
                          .copyWith(
                            fontSize: _Constants.titleFontSize,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            color: onPrimary,
                          ),
                    ),
                  ),
                ),
                Positioned(
                  left: _Constants.textLeft,
                  top: _Constants.subtitleTop,
                  width: _Constants.textWidth,
                  height: _Constants.subtitleHeight,
                  child: Center(
                    child: Text(
                      l10n.welfarePosterSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.bodySmall)
                          .textStyle
                          .copyWith(
                            fontSize: _Constants.subtitleFontSize,
                            fontWeight: FontWeight.w500,
                            color: onPrimary.withValues(
                              alpha: _Constants.subtitleAlpha,
                            ),
                          ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: _Constants.entryTop,
                  width: _Constants.posterWidth,
                  height: _Constants.entryHeight,
                  child: Container(
                    color: context.appColor(AppColorSet.surface),
                    child: Stack(
                      children: [
                        Positioned(
                          left: _Constants.entryCoinLeft,
                          top: _Constants.entryCoinTop,
                          width: _Constants.entryCoinSize,
                          height: _Constants.entryCoinSize,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: warning,
                                ),
                              ),
                              Container(
                                width: _Constants.entryCoinRingSize,
                                height: _Constants.entryCoinRingSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: gold,
                                    width: _Constants.entryCoinRingWidth,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: _Constants.entryRewardLeft,
                          top: _Constants.entryRewardTop,
                          width: _Constants.entryRewardWidth,
                          height: _Constants.entryRewardHeight,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.welfarePageTitle,
                              style: context
                                  .appTypography(AppFontSet.titleSmall)
                                  .textStyle
                                  .copyWith(
                                    fontSize: _Constants.entryRewardFontSize,
                                    fontWeight: FontWeight.w700,
                                    height: 1,
                                    color: context.appColor(
                                      AppColorSet.textPrimary,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: _Constants.entryHintLeft,
                          top: _Constants.entryHintTop,
                          width: _Constants.entryHintWidth,
                          height: _Constants.entryHintHeight,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              l10n.welfarePosterEntryHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context
                                  .appTypography(AppFontSet.caption)
                                  .textStyle
                                  .copyWith(
                                    fontSize: _Constants.entryHintFontSize,
                                    color: context.appColor(
                                      AppColorSet.textSecondary,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: _Constants.entryButtonLeft,
                          top: _Constants.entryButtonTop,
                          width: _Constants.entryButtonWidth,
                          height: _Constants.entryButtonHeight,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(
                                context.appShape(AppShapeSet.radiusPill),
                              ),
                            ),
                            child: Text(
                              l10n.welfarePosterEntryAction,
                              style: context
                                  .appTypography(AppFontSet.titleSmall)
                                  .textStyle
                                  .copyWith(
                                    fontSize: _Constants.entryButtonFontSize,
                                    fontWeight: FontWeight.w700,
                                    color: onPrimary,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: _Constants.closeGap),
        Semantics(
          button: true,
          label: AppLocalizations.of(context).commonClose,
          child: GestureDetector(
            onTap: onClose,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: _Constants.closeSize,
              height: _Constants.closeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context
                    .appColor(AppColorSet.surface)
                    .withValues(alpha: _Constants.closeAlpha),
              ),
              child: Icon(
                AppIcons.close,
                size: _Constants.closeIconSize,
                color: context.appColor(AppColorSet.textPrimary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DecorCircle extends StatelessWidget {
  const _DecorCircle({
    required this.left,
    required this.top,
    required this.size,
    required this.color,
  });

  final double left;
  final double top;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({
    required this.size,
    required this.thickness,
    required this.color,
  });

  final double size;
  final double thickness;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SparklePainter(
          size: size,
          thickness: thickness,
          color: color,
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter({
    required this.size,
    required this.thickness,
    required this.color,
  });

  final double size;
  final double thickness;
  final Color color;

  @override
  void paint(Canvas canvas, Size paintSize) {
    final paint = Paint()..color = color;
    final center = Offset(size / 2, size / 2);
    canvas.drawRect(
      Rect.fromCenter(center: center, width: thickness, height: size),
      paint,
    );
    canvas.drawRect(
      Rect.fromCenter(center: center, width: size, height: thickness),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.size != size ||
      oldDelegate.thickness != thickness ||
      oldDelegate.color != color;
}

class _CenteredText extends StatelessWidget {
  const _CenteredText({
    required this.text,
    required this.fontSize,
    required this.fontWeight,
    required this.color,
  });

  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      style: context
          .appTypography(AppFontSet.bodySmall)
          .textStyle
          .copyWith(
            fontSize: fontSize,
            fontWeight: fontWeight,
            height: 1,
            color: color,
          ),
    );
  }
}

class _SparkleSpec {
  const _SparkleSpec({
    required this.left,
    required this.top,
    required this.size,
  });

  final double left;
  final double top;
  final double size;
}

abstract class _Constants {
  static const double posterWidth = 288;
  static const double posterHeight = 480;
  static const double posterShadowAlpha = 0.35;

  static const double decor1Left = 150;
  static const double decor1Top = 26;
  static const double decor1Size = 130;
  static const double decor1Alpha = 0.25;
  static const double decor2Left = 10;
  static const double decor2Top = 132;
  static const double decor2Size = 86;
  static const double decor2Alpha = 0.2;
  static const double decor3Left = 220;
  static const double decor3Top = 188;
  static const double decor3Size = 44;
  static const double decor3Alpha = 0.25;

  static const double tagLeft = 88;
  static const double tagTop = 18;
  static const double tagWidth = 112;
  static const double tagHeight = 24;
  static const double tagAlpha = 0.18;
  static const double tagFontSize = 11;

  static const double calendarLeft = 62;
  static const double calendarTop = 70;
  static const double calendarWidth = 104;
  static const double calendarHeight = 98;
  static const double calendarHeaderHeight = 26;
  static const double calendarHeaderAlpha = 0.2;
  static const double calendarGlyphFontSize = 30;
  static const List<double> calendarRingLefts = [84, 136];
  static const double calendarRingTop = 62;
  static const double calendarRingWidth = 8;
  static const double calendarRingHeight = 16;
  static const double calendarRingRadius = 4;

  static const double coinBigLeft = 182;
  static const double coinBigTop = 136;
  static const double coinBigSize = 60;
  static const double coinBigRingSize = 48;
  static const double coinBigRingWidth = 2;
  static const double coinBigFontSize = 13;
  static const double coinSmallLeft = 38;
  static const double coinSmallTop = 156;
  static const double coinSmallSize = 34;
  static const double coinSmallRingSize = 24;
  static const double coinSmallRingWidth = 1.5;
  static const double coinSmallRingAlpha = 0.7;

  static const double sparkleThickness = 2;
  static const List<_SparkleSpec> sparkles = [
    _SparkleSpec(left: 37, top: 80, size: 14),
    _SparkleSpec(left: 233, top: 81, size: 10),
    _SparkleSpec(left: 221, top: 209, size: 9),
    _SparkleSpec(left: 43, top: 215, size: 9),
  ];

  static const double textLeft = 16;
  static const double textWidth = 256;
  static const double titleTop = 226;
  static const double titleHeight = 42;
  static const double titleFontSize = 30;
  static const double subtitleTop = 272;
  static const double subtitleHeight = 18;
  static const double subtitleFontSize = 12;
  static const double subtitleAlpha = 0.9;

  static const double entryTop = 336;
  static const double entryHeight = 144;
  static const double entryCoinLeft = 18;
  static const double entryCoinTop = 16;
  static const double entryCoinSize = 20;
  static const double entryCoinRingSize = 12;
  static const double entryCoinRingWidth = 1.5;
  static const double entryRewardLeft = 44;
  static const double entryRewardTop = 12;
  static const double entryRewardWidth = 230;
  static const double entryRewardHeight = 26;
  static const double entryRewardFontSize = 15;
  static const double entryHintLeft = 18;
  static const double entryHintTop = 41;
  static const double entryHintWidth = 256;
  static const double entryHintHeight = 16;
  static const double entryHintFontSize = 11;
  static const double entryButtonLeft = 16;
  static const double entryButtonTop = 68;
  static const double entryButtonWidth = 256;
  static const double entryButtonHeight = 44;
  static const double entryButtonFontSize = 15;

  static const double closeGap = 18;
  static const double closeSize = 32;
  static const double closeAlpha = 0.95;
  static const double closeIconSize = 18;
}
