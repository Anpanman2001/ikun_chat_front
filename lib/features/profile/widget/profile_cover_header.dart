import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';

/// 我的页 P7 视觉封面：风景大图 + 压边白边大头像 + 昵称/ID/排名徽章。
class ProfileCoverHeader extends StatelessWidget {
  const ProfileCoverHeader({
    super.key,
    required this.userName,
    required this.userId,
    required this.avatarUrl,
    required this.rank,
    required this.signature,
    required this.onEditProfile,
    required this.onOpenSettings,
    required this.onEditAvatar,
  });

  final String userName;
  final String userId;
  final String? avatarUrl;
  final int rank;
  final String signature;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenSettings;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final name = userName;
    final totalHeight = _Constants.coverHeight + _Constants.avatarBottomSpace;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: _Constants.coverHeight,
                child: _buildCover(context, topInset),
              ),
              Positioned(
                left: AppSpacing.lg,
                top: _Constants.coverHeight - _Constants.avatarOverhang,
                child: _buildAvatar(context),
              ),
              Positioned(
                left: _Constants.infoLeft,
                right: AppSpacing.lg,
                top: _Constants.coverHeight - AppSpacing.xs,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context
                                .appTypography(AppFontSet.title)
                                .textStyle
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        _RankPill(rank: rank),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs / 2),
                    Text(
                      l10n.profileEditUserId(userId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            signature,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
        ),
      ],
    );
  }

  Widget _buildCover(BuildContext context, double topInset) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppAssets.profileCover, fit: BoxFit.cover),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topInset + 72,
          child: const AppImageScrim(topAlpha: 0.34, bottomAlpha: 0, radius: 0),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 64,
          child: AppImageScrim(
            topAlpha: 0,
            bottomAlpha: 0.22,
            radius: context.appShape(AppShapeSet.radiusXs),
          ),
        ),
        Positioned(
          top: topInset + AppSpacing.sm,
          right: AppSpacing.lg,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GlassAction(
                onTap: onEditProfile,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.edit,
                      size: 14,
                      color: context.appColor(AppColorSet.textOnPrimary),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      AppLocalizations.of(context).profileEditTitle,
                      style: context
                          .appTypography(AppFontSet.labelSmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              _GlassAction(
                onTap: onOpenSettings,
                circle: true,
                child: Icon(
                  AppIcons.settings,
                  size: 18,
                  color: context.appColor(AppColorSet.textOnPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final initial = userName.isNotEmpty ? userName.substring(0, 1) : '?';
    return Container(
      padding: const EdgeInsets.all(_Constants.avatarRingWidth),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: context.appColor(AppColorSet.shadow),
            blurRadius: AppSpacing.md,
            offset: const Offset(0, AppSpacing.xs),
          ),
        ],
      ),
      child: AppAvatar(
        initial: initial,
        imageUrl: avatarUrl,
        diameter: _Constants.avatarInnerDiameter,
        onTap: onEditAvatar,
      ),
    );
  }
}

class _RankPill extends StatelessWidget {
  const _RankPill({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final primary = context.appColor(AppColorSet.fillPrimary);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.fillPrimarySubtle),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusPill),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.vip, size: 13, color: primary),
          SizedBox(width: AppSpacing.xs),
          Text(
            AppLocalizations.of(context).profileRank(rank),
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _GlassAction extends StatelessWidget {
  const _GlassAction({
    required this.onTap,
    required this.child,
    this.circle = false,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appColor(AppColorSet.textPrimary).withValues(alpha: 0.38),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusPill),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 32,
          width: circle ? 32 : null,
          padding: circle
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const double coverHeight = 196;
  static const double avatarOverhang = 44;
  static const double avatarRingWidth = 4;
  static const double avatarInnerDiameter = 82;
  static const double avatarBottomSpace = 50;
  static const double infoLeft = 116;
}
