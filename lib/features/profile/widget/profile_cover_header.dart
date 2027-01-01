import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';

/// 我的页 P7-4 封面：200 高封面、90 白边头像压边(y=154)、昵称+浅紫等级胶囊(y=198)、NO.编号与签名。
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
    final name = userName;
    final serial = userId.isEmpty ? '000000' : userId.padLeft(6, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 244,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 200,
                child: _buildCover(context),
              ),
              Positioned(left: 14, top: 154, child: _buildAvatar(context)),
              Positioned(
                left: 114,
                right: AppSpacing.lg,
                top: 198,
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
                                .copyWith(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  height: 28 / 20,
                                  color: context.appColor(
                                    AppColorSet.textPrimary,
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _RankPill(level: rank),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'NO.$serial',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.bodySmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textTertiary),
                            fontSize: 11,
                            height: 16 / 11,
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
            6,
            AppSpacing.lg,
            0,
          ),
          child: Text(
            signature,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(
                  color: context.appColor(AppColorSet.textMuted),
                  fontSize: 11.5,
                  height: 18 / 11.5,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildCover(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(AppAssets.profileCover, fit: BoxFit.cover),
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 72,
          child: AppImageScrim(topAlpha: 0.36, bottomAlpha: 0, radius: 0),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 100,
          child: AppImageScrim(topAlpha: 0, bottomAlpha: 0.28, radius: 0),
        ),
        Positioned(
          top: topInset + 12,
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
                      Icons.edit_outlined,
                      size: 12,
                      color: context.appColor(AppColorSet.textOnPrimary),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      AppLocalizations.of(context).profileEditTitle,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _GlassAction(
                onTap: onOpenSettings,
                circle: true,
                child: Icon(
                  Icons.settings_outlined,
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
      width: 90,
      height: 90,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        shape: BoxShape.circle,
      ),
      child: AppAvatar(
        initial: initial,
        imageUrl: avatarUrl,
        fallbackAsset: AppAssets.meAvatar,
        diameter: 82,
        onTap: onEditAvatar,
      ),
    );
  }
}

class _RankPill extends StatelessWidget {
  const _RankPill({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final primary = context.appColor(AppColorSet.fillPrimary);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.fillPrimaryTint),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.vip, size: 12, color: primary),
          const SizedBox(width: 3),
          Text(
            AppLocalizations.of(context).profileLevelBadge('$level'),
            maxLines: 1,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  color: primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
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
      color: context.appColor(AppColorSet.textPrimary).withValues(alpha: 0.36),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 28,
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
