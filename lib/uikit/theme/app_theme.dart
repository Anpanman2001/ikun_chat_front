import 'package:flutter/material.dart';

import 'app_color_set.dart';
import 'app_font_set.dart';
import 'app_palette.dart';
import 'app_shape_set.dart';
import 'app_typography.dart';

/// 主题接口：把语义色集 / 字体集 / 形状集映射到具体值。
abstract class AppThemeProviding {
  Color color(AppColorSet set);
  AppTypography typography(AppFontSet set);
  double shape(AppShapeSet set);
}

/// 亮色主题。
class AppLightTheme implements AppThemeProviding {
  const AppLightTheme();

  @override
  Color color(AppColorSet set) => switch (set) {
    AppColorSet.background => AppPalette.neutral50,
    AppColorSet.surface => AppPalette.neutral0,
    AppColorSet.surfaceElevated => AppPalette.neutral0,
    AppColorSet.surfaceDisabled => AppPalette.neutral100,
    AppColorSet.glassSurface => AppPalette.white(0.72),
    AppColorSet.glassBorder => AppPalette.white(0.6),
    AppColorSet.overlayScrim => AppPalette.black(0.38),
    AppColorSet.brandWash => AppPalette.brand50,
    AppColorSet.successGlow => AppPalette.success100,
    AppColorSet.shadow => AppPalette.black(0.08),

    AppColorSet.textPrimary => AppPalette.neutral900,
    AppColorSet.textSecondary => AppPalette.neutral600,
    AppColorSet.textTertiary => AppPalette.neutral400,
    AppColorSet.textMuted => AppPalette.neutral500,
    AppColorSet.textOnPrimary => AppPalette.neutral0,
    AppColorSet.textInverse => AppPalette.neutral0,

    AppColorSet.fillPrimary => AppPalette.brand500,
    AppColorSet.fillPrimarySubtle => AppPalette.brand50,
    AppColorSet.fillPrimaryTint => AppPalette.brand100,
    AppColorSet.fillPrimaryStrong => AppPalette.brand700,
    AppColorSet.fillNeutral => AppPalette.neutral100,

    AppColorSet.fillSuccess => AppPalette.success500,
    AppColorSet.fillSuccessSubtle => AppPalette.success50,
    AppColorSet.fillWarning => AppPalette.warning500,
    AppColorSet.fillWarningSubtle => AppPalette.warning50,
    AppColorSet.fillDanger => AppPalette.danger500,
    AppColorSet.fillDangerSubtle => AppPalette.danger50,
    AppColorSet.fillInfo => AppPalette.info500,
    AppColorSet.fillInfoSubtle => AppPalette.info50,

    AppColorSet.iconPrimary => AppPalette.neutral800,
    AppColorSet.iconSecondary => AppPalette.neutral500,
    AppColorSet.iconOnPrimary => AppPalette.neutral0,
    AppColorSet.iconDanger => AppPalette.danger500,

    AppColorSet.border => AppPalette.neutral200,
    AppColorSet.borderStrong => AppPalette.neutral400,
    AppColorSet.divider => AppPalette.neutral100,
    AppColorSet.focus => AppPalette.brand500,

    AppColorSet.success => AppPalette.success500,
    AppColorSet.warning => AppPalette.warning500,
    AppColorSet.danger => AppPalette.danger500,
    AppColorSet.info => AppPalette.info500,

    AppColorSet.gold => AppPalette.gold,
    AppColorSet.transparent => AppPalette.transparent,
    AppColorSet.gameBackdrop => AppPalette.gameNight,
    AppColorSet.gameCardSurface => AppPalette.gameNightCard,
    AppColorSet.brandAccent => AppPalette.brand400,
    AppColorSet.accentPink => AppPalette.pink500,
    AppColorSet.accentTeal => AppPalette.teal600,
    AppColorSet.warningSoft => AppPalette.warning300,
    AppColorSet.accentPurpleMid => AppPalette.brandMid,
    AppColorSet.accentPinkSoft => AppPalette.pink400,
    AppColorSet.accentTealSoft => AppPalette.teal400,
    AppColorSet.accentAmber => AppPalette.amber400,
    AppColorSet.accentOrange => AppPalette.orange500,
    AppColorSet.accentOrangeSoft => AppPalette.orange400,
    AppColorSet.warningPale => AppPalette.yellowPale,
    AppColorSet.textOnWarning => AppPalette.brownDeep,
    AppColorSet.onlineDot => AppPalette.onlineGreen,
    AppColorSet.likeRose => AppPalette.likeRose,
    AppColorSet.gameTabSurface => AppPalette.gameNightBar,
    AppColorSet.gameTabBorder => AppPalette.gameNightLine,
    AppColorSet.gameTabInactive => AppPalette.gameTabMuted,
  };

  @override
  AppTypography typography(AppFontSet set) => switch (set) {
    AppFontSet.display => AppTypography.of(
      fontSize: 36,
      height: 44,
      fontWeight: FontWeight.w700,
    ),
    AppFontSet.headline => AppTypography.of(
      fontSize: 28,
      height: 36,
      fontWeight: FontWeight.w700,
    ),
    AppFontSet.titleLarge => AppTypography.of(
      fontSize: 22,
      height: 30,
      fontWeight: FontWeight.w600,
    ),
    AppFontSet.title => AppTypography.of(
      fontSize: 20,
      height: 28,
      fontWeight: FontWeight.w600,
    ),
    AppFontSet.titleSmall => AppTypography.of(
      fontSize: 16,
      height: 24,
      fontWeight: FontWeight.w600,
    ),
    AppFontSet.bodyLarge => AppTypography.of(fontSize: 16, height: 24),
    AppFontSet.body => AppTypography.of(fontSize: 14, height: 22),
    AppFontSet.bodySmall => AppTypography.of(fontSize: 12, height: 18),
    AppFontSet.labelLarge => AppTypography.of(
      fontSize: 16,
      height: 22,
      fontWeight: FontWeight.w500,
    ),
    AppFontSet.label => AppTypography.of(
      fontSize: 14,
      height: 20,
      fontWeight: FontWeight.w500,
    ),
    AppFontSet.labelSmall => AppTypography.of(
      fontSize: 12,
      height: 16,
      fontWeight: FontWeight.w500,
    ),
    AppFontSet.caption => AppTypography.of(fontSize: 12, height: 16),
    AppFontSet.overline => AppTypography.of(
      fontSize: 11,
      height: 14,
      letterSpacing: 0.8,
      fontWeight: FontWeight.w600,
    ),
  };

  @override
  double shape(AppShapeSet set) => switch (set) {
    AppShapeSet.radiusXs => 4,
    AppShapeSet.radiusSm => 8,
    AppShapeSet.radiusMd => 12,
    AppShapeSet.radiusLg => 16,
    AppShapeSet.radiusCard => 12,
    AppShapeSet.radiusXl => 24,
    AppShapeSet.radiusPill => 999,
    AppShapeSet.borderWidthThin => 0.5,
    AppShapeSet.borderWidth => 1,
    AppShapeSet.borderWidthThick => 2,
  };
}

/// 暗色主题：与亮色主题共享字体和形状，只覆盖语义色映射。
class AppDarkTheme implements AppThemeProviding {
  const AppDarkTheme();

  @override
  Color color(AppColorSet set) => switch (set) {
    AppColorSet.background => AppPalette.neutral1000,
    AppColorSet.surface => AppPalette.neutral900,
    AppColorSet.surfaceElevated => AppPalette.neutral800,
    AppColorSet.surfaceDisabled => AppPalette.neutral700,
    AppColorSet.glassSurface => AppPalette.white(0.08),
    AppColorSet.glassBorder => AppPalette.white(0.14),
    AppColorSet.overlayScrim => AppPalette.black(0.6),
    AppColorSet.brandWash => AppPalette.brand900,
    AppColorSet.successGlow => AppPalette.success700,
    AppColorSet.shadow => AppPalette.black(0.45),

    AppColorSet.textPrimary => AppPalette.neutral50,
    AppColorSet.textSecondary => AppPalette.neutral300,
    AppColorSet.textTertiary => AppPalette.neutral500,
    AppColorSet.textMuted => AppPalette.neutral400,
    AppColorSet.textOnPrimary => AppPalette.neutral0,
    AppColorSet.textInverse => AppPalette.neutral900,

    AppColorSet.fillPrimary => AppPalette.brand400,
    AppColorSet.fillPrimarySubtle => AppPalette.brand900,
    AppColorSet.fillPrimaryTint => AppPalette.brand800,
    AppColorSet.fillPrimaryStrong => AppPalette.brand300,
    AppColorSet.fillNeutral => AppPalette.neutral800,

    AppColorSet.fillSuccess => AppPalette.success300,
    AppColorSet.fillSuccessSubtle => AppPalette.success700,
    AppColorSet.fillWarning => AppPalette.warning300,
    AppColorSet.fillWarningSubtle => AppPalette.warning700,
    AppColorSet.fillDanger => AppPalette.danger300,
    AppColorSet.fillDangerSubtle => AppPalette.danger700,
    AppColorSet.fillInfo => AppPalette.info300,
    AppColorSet.fillInfoSubtle => AppPalette.info700,

    AppColorSet.iconPrimary => AppPalette.neutral100,
    AppColorSet.iconSecondary => AppPalette.neutral400,
    AppColorSet.iconOnPrimary => AppPalette.neutral0,
    AppColorSet.iconDanger => AppPalette.danger300,

    AppColorSet.border => AppPalette.neutral700,
    AppColorSet.borderStrong => AppPalette.neutral500,
    AppColorSet.divider => AppPalette.neutral800,
    AppColorSet.focus => AppPalette.brand400,

    AppColorSet.success => AppPalette.success300,
    AppColorSet.warning => AppPalette.warning300,
    AppColorSet.danger => AppPalette.danger300,
    AppColorSet.info => AppPalette.info300,

    AppColorSet.gold => AppPalette.gold,
    AppColorSet.transparent => AppPalette.transparent,
    AppColorSet.gameBackdrop => AppPalette.gameNight,
    AppColorSet.gameCardSurface => AppPalette.gameNightCard,
    AppColorSet.brandAccent => AppPalette.brand400,
    AppColorSet.accentPink => AppPalette.pink500,
    AppColorSet.accentTeal => AppPalette.teal600,
    AppColorSet.warningSoft => AppPalette.warning300,
    AppColorSet.accentPurpleMid => AppPalette.brandMid,
    AppColorSet.accentPinkSoft => AppPalette.pink400,
    AppColorSet.accentTealSoft => AppPalette.teal400,
    AppColorSet.accentAmber => AppPalette.amber400,
    AppColorSet.accentOrange => AppPalette.orange500,
    AppColorSet.accentOrangeSoft => AppPalette.orange400,
    AppColorSet.warningPale => AppPalette.yellowPale,
    AppColorSet.textOnWarning => AppPalette.brownDeep,
    AppColorSet.onlineDot => AppPalette.onlineGreen,
    AppColorSet.likeRose => AppPalette.likeRose,
    AppColorSet.gameTabSurface => AppPalette.gameNightBar,
    AppColorSet.gameTabBorder => AppPalette.gameNightLine,
    AppColorSet.gameTabInactive => AppPalette.gameTabMuted,
  };

  @override
  AppTypography typography(AppFontSet set) =>
      const AppLightTheme().typography(set);

  @override
  double shape(AppShapeSet set) => const AppLightTheme().shape(set);
}
