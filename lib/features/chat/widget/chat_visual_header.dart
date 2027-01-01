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
import '../model/chat_insight.dart';

/// 会话故事光环横排：取真实会话头像首字 + 紫色渐变环，点击直达会话。
class ChatStoryStrip extends StatelessWidget {
  const ChatStoryStrip({
    super.key,
    required this.sessions,
    required this.onTapSession,
  });

  final List<ChatSessionSummary> sessions;
  final ValueChanged<ChatSessionSummary> onTapSession;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: sessions.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (context, index) {
          final s = sessions[index];
          final initial = s.username.isNotEmpty ? s.username[0] : '?';
          return GestureDetector(
            onTap: () => onTapSession(s),
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 56,
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          context.appColor(AppColorSet.brandAccent),
                          context.appColor(AppColorSet.fillPrimary),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.appColor(AppColorSet.surface),
                            ),
                            child: AppAvatar(initial: initial, diameter: 38),
                          ),
                        ),
                        if (s.unread > 0)
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.appColor(AppColorSet.fillDanger),
                                border: Border.all(
                                  color: context.appColor(AppColorSet.surface),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    s.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textSecondary),
                          fontSize: 10,
                        ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 精选圈子大图卡（群聊优先，封面使用本地打包美术图，文案取真实会话信息）。
class ChatFeaturedGroupCard extends StatelessWidget {
  const ChatFeaturedGroupCard({
    super.key,
    required this.session,
    required this.coverAsset,
    required this.onTap,
  });

  final ChatSessionSummary session;
  final String coverAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final isGroup = session.username.contains('群');
    final radius = context.appShape(AppShapeSet.radiusXl);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Material(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 136,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(coverAsset, fit: BoxFit.cover),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 104,
                  child: AppImageScrim(
                    topAlpha: 0,
                    bottomAlpha: 0.82,
                    radius: 0,
                  ),
                ),
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: _CoverTag(
                    label: isGroup ? l10n.chatFilterGroup : l10n.chatDirectTag,
                    color: context.appColor(AppColorSet.fillPrimary),
                  ),
                ),
                if (session.unread > 0)
                  Positioned(
                    top: AppSpacing.md,
                    right: AppSpacing.md,
                    child: _CoverTag(
                      label: '${session.unread}',
                      color: context.appColor(AppColorSet.fillDanger),
                    ),
                  ),
                Positioned(
                  left: AppSpacing.lg,
                  right: 56,
                  bottom: AppSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        session.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.titleSmall)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs / 2),
                      Text(
                        session.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(color: onPrimary.withValues(alpha: 0.9)),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: AppSpacing.md,
                  bottom: AppSpacing.lg + 6,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: onPrimary.withValues(alpha: 0.95),
                    ),
                    child: Icon(
                      AppIcons.chevronRight,
                      size: 18,
                      color: context.appColor(AppColorSet.fillPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 双列小封面卡：补充展示更多活跃群聊 / 会话。
class ChatMiniGroupCard extends StatelessWidget {
  const ChatMiniGroupCard({
    super.key,
    required this.session,
    required this.coverAsset,
    required this.onTap,
  });

  final ChatSessionSummary session;
  final String coverAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final isGroup = session.username.contains('群');

    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 108,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(coverAsset, fit: BoxFit.cover),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 84,
                child: AppImageScrim(topAlpha: 0, bottomAlpha: 0.85, radius: 0),
              ),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: _CoverTag(
                  label: isGroup ? l10n.chatFilterGroup : l10n.chatDirectTag,
                  color: context.appColor(AppColorSet.fillPrimary),
                ),
              ),
              Positioned(
                left: AppSpacing.sm + 2,
                right: AppSpacing.sm + 2,
                bottom: AppSpacing.sm + 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      session.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.labelSmall)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      session.lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: onPrimary.withValues(alpha: 0.88),
                            fontSize: 10,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverTag extends StatelessWidget {
  const _CoverTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusPill),
        ),
      ),
      child: Text(
        label,
        style: context
            .appTypography(AppFontSet.caption)
            .textStyle
            .copyWith(
              color: context.appColor(AppColorSet.textOnPrimary),
              fontSize: 10,
              height: 14 / 10,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
