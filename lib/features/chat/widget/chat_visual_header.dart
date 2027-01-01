import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';
import '../model/chat_insight.dart';

/// 会话故事光环横排：「我的状态」+ 4 位好友（真实会话优先，不足时用本地头像占位补齐 5 槽位）。
class ChatStoryStrip extends StatelessWidget {
  const ChatStoryStrip({
    super.key,
    required this.sessions,
    required this.onTapSession,
    required this.onTapSelfStatus,
    this.userAvatarUrl,
    this.userName = '',
  });

  final List<ChatSessionSummary> sessions;
  final ValueChanged<ChatSessionSummary> onTapSession;
  final VoidCallback onTapSelfStatus;
  final String? userAvatarUrl;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final demoNames = [
      l10n.chatStoryDemoName1,
      l10n.chatStoryDemoName2,
      l10n.chatStoryDemoName3,
      l10n.chatStoryDemoName4,
    ];
    final selfInitial = userName.isNotEmpty ? userName[0] : '?';

    return SizedBox(
      height: 76,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              width: 64,
              child: GestureDetector(
                onTap: onTapSelfStatus,
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: Stack(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.appColor(
                                AppColorSet.fillPrimarySubtle,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 5,
                            top: 5,
                            child: AppAvatar(
                              initial: selfInitial,
                              imageUrl: userAvatarUrl,
                              fallbackAsset: AppAssets.meAvatar,
                              diameter: 44,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: context.appColor(
                                  AppColorSet.fillPrimary,
                                ),
                              ),
                              child: Icon(
                                Icons.add_rounded,
                                size: 12,
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.chatStoryMyStatus,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textMuted),
                            fontSize: 9.5,
                            height: 15 / 9.5,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            for (var i = 0; i < 4; i++)
              _contactItem(
                context,
                index: i,
                session: i < sessions.length ? sessions[i] : null,
                fallbackName: demoNames[i],
              ),
          ],
        ),
      ),
    );
  }

  Widget _contactItem(
    BuildContext context, {
    required int index,
    required ChatSessionSummary? session,
    required String fallbackName,
  }) {
    final label = session?.username ?? fallbackName;
    final showOnline = session != null || index < 2;
    final highlight = session == null && index == 0;

    return SizedBox(
      width: 64,
      child: GestureDetector(
        onTap: () {
          if (session != null) {
            onTapSession(session);
          } else if (sessions.isNotEmpty) {
            onTapSession(sessions.first);
          }
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: Stack(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          context.appColor(AppColorSet.brandAccent),
                          context.appColor(AppColorSet.fillPrimary),
                        ],
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.appColor(AppColorSet.surface),
                      ),
                      child: AppAvatar(
                        initial: label.isNotEmpty ? label[0] : '?',
                        fallbackAsset: AppAssets.storyFaceAssets[index],
                        diameter: 44,
                      ),
                    ),
                  ),
                  if (showOnline)
                    Positioned(
                      right: 1,
                      bottom: 4,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appColor(AppColorSet.onlineDot),
                          border: Border.all(
                            color: context.appColor(AppColorSet.surface),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context
                  .appTypography(AppFontSet.caption)
                  .textStyle
                  .copyWith(
                    color: context.appColor(
                      highlight
                          ? AppColorSet.fillPrimary
                          : AppColorSet.textMuted,
                    ),
                    fontSize: 9.5,
                    height: 15 / 9.5,
                    fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 精选圈子大图卡：严格对齐 P7-1（328×148 r20、双角标、底部两行文案与白色箭头圆钮）。
class ChatFeaturedGroupCard extends StatelessWidget {
  const ChatFeaturedGroupCard({
    super.key,
    required this.coverAsset,
    required this.tagLabel,
    required this.tribeLabel,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String coverAsset;
  final String tagLabel;
  final String tribeLabel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 148,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(coverAsset, fit: BoxFit.cover),
              const Positioned.fill(
                child: AppImageScrim(
                  topAlpha: 0.05,
                  bottomAlpha: 0.82,
                  radius: 20,
                ),
              ),
              Positioned(
                top: 11,
                left: 12,
                child: Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: context
                        .appColor(AppColorSet.textPrimary)
                        .withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appColor(AppColorSet.onlineDot),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        tagLabel,
                        maxLines: 1,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontSize: 9.5,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 11,
                right: 12,
                child: Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context
                        .appColor(AppColorSet.fillPrimary)
                        .withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    tribeLabel,
                    maxLines: 1,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontSize: 9.5,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 54,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.titleSmall)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontWeight: FontWeight.w700,
                            height: 24 / 16,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: onPrimary.withValues(alpha: 0.94),
                            fontSize: 10.5,
                            height: 18 / 10.5,
                            fontWeight: FontWeight.w400,
                          ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: 10,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onPrimary.withValues(alpha: 0.95),
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: context.appColor(AppColorSet.fillPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 正在热聊小封面卡：严格对齐 P7-1（158×120 r16、左上紫色标签、底部标题+人数/新消息副行）。
class ChatMiniGroupCard extends StatelessWidget {
  const ChatMiniGroupCard({
    super.key,
    required this.coverAsset,
    required this.tagLabel,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String coverAsset;
  final String tagLabel;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(coverAsset, fit: BoxFit.cover),
              const Positioned.fill(
                child: AppImageScrim(
                  topAlpha: 0.06,
                  bottomAlpha: 0.8,
                  radius: 16,
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  height: 19,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context
                        .appColor(AppColorSet.fillPrimary)
                        .withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(9.5),
                  ),
                  child: Text(
                    tagLabel,
                    maxLines: 1,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontSize: 9,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.label)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontSize: 12.5,
                            height: 20 / 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontSize: 9.5,
                            height: 15 / 9.5,
                            fontWeight: FontWeight.w500,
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

/// 会话列表行卡：对齐 P7-1 白底 72 高卡片、48×48 圆角缩略图、时间与紫色圆形未读角标。
class ChatSessionTile extends StatelessWidget {
  const ChatSessionTile({
    super.key,
    required this.session,
    required this.thumbAsset,
    required this.timeLabel,
    required this.onTap,
    this.subtitle,
  });

  final ChatSessionSummary session;
  final String thumbAsset;
  final String timeLabel;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                  child: Image.asset(
                    thumbAsset,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.label)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.textPrimary),
                              fontSize: 12.5,
                              height: 20 / 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle ?? session.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.textMuted),
                              fontSize: 10.5,
                              height: 16 / 10.5,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      timeLabel,
                      maxLines: 1,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textTertiary),
                            fontSize: 9.5,
                            height: 15 / 9.5,
                          ),
                    ),
                    if (session.unread > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                        child: Text(
                          '${session.unread}',
                          maxLines: 1,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                                fontSize: 10,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
