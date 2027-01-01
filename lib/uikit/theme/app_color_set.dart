/// 语义色集：业务代码只依赖语义，不直接依赖具体色值。
///
/// 主题实现负责把每个语义映射到 [AppPalette] 中的具体颜色，
/// 并可按亮色/暗色模式返回不同结果。
enum AppColorSet {
  // 背景
  background,
  surface,
  surfaceElevated,
  surfaceDisabled,
  glassSurface,
  glassBorder,
  overlayScrim,
  brandWash,
  successGlow,

  // 阴影
  shadow,

  // 文字
  textPrimary,
  textSecondary,
  textTertiary,
  textMuted,
  textOnPrimary,
  textInverse,

  // 填充 / 品牌
  fillPrimary,
  fillPrimarySubtle,
  fillPrimaryTint,
  fillPrimaryStrong,
  fillNeutral,

  // 语义填充
  fillSuccess,
  fillSuccessSubtle,
  fillWarning,
  fillWarningSubtle,
  fillDanger,
  fillDangerSubtle,
  fillInfo,
  fillInfoSubtle,

  // 图标
  iconPrimary,
  iconSecondary,
  iconOnPrimary,
  iconDanger,

  // 边框 / 分割线
  border,
  borderStrong,
  divider,
  focus,

  // 状态
  success,
  warning,
  danger,
  info,

  // 固定语义（不随主题变化）
  gold,
  transparent,
  gameBackdrop,
  gameCardSurface,
  brandAccent,
  accentPink,
  accentTeal,
  warningSoft,
  accentPurpleMid,
  accentPinkSoft,
  accentTealSoft,
  accentAmber,
  accentOrange,
  accentOrangeSoft,
  warningPale,
  textOnWarning,
  onlineDot,
  likeRose,
  gameTabSurface,
  gameTabBorder,
  gameTabInactive,
}
