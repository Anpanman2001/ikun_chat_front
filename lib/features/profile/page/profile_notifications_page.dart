import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import 'package:chatfront/core/router/app_routes.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_font_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_shape_set.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_card.dart';
import '../controller/profile_notifications_controller.dart';
import '../model/profile_notification_item.dart';
import '../widget/profile_secondary_scaffold.dart';

class ProfileNotificationsPage extends StatelessWidget {
  const ProfileNotificationsPage({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileNotificationsController()..initialize(),
      child: ProfileNotificationsView(args: args),
    );
  }
}

class ProfileNotificationsView extends StatelessWidget {
  const ProfileNotificationsView({super.key, required this.args});

  final ProfileRouteArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ProfileNotificationsController>();

    return ProfileSecondaryScaffold(
      title: l10n.profileMessages,
      args: args,
      activeTab: 0,
      actions: [
        FHeaderAction(
          icon: Icon(
            AppIcons.check,
            size: AppSpacing.lg,
            color: context.appColor(AppColorSet.textSecondary),
          ),
          onPress: controller.markAllRead,
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _FilterPill(
                      label: l10n.profileNotificationsAll,
                      selected: controller.filter == 'all',
                      onTap: () => controller.setFilter('all'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _FilterPill(
                      label: l10n.profileNotificationsUnread,
                      selected: controller.filter == 'unread',
                      onTap: () => controller.setFilter('unread'),
                    ),
                  ],
                ),
                if (controller.unreadCount > 0) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: context.appColor(AppColorSet.fillPrimarySubtle),
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusMd),
                      ),
                    ),
                    child: Text(
                      l10n.profileNotificationsHint(controller.unreadCount),
                      style: context.appTypography(AppFontSet.bodySmall).textStyle.copyWith(
                            color: context.appColor(AppColorSet.fillPrimary),
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: controller.loading
                ? const Center(child: CircularProgressIndicator())
                : controller.visibleItems.isEmpty
                    ? Center(
                        child: Text(
                          l10n.profileNotificationsEmpty,
                          style: context.appTypography(AppFontSet.body).textStyle.copyWith(
                                color: context.appColor(AppColorSet.textTertiary),
                              ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: controller.visibleItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final item = controller.visibleItems[index];
                          return _NotificationTile(item: item);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = selected
        ? context.appColor(AppColorSet.fillPrimary)
        : context.appColor(AppColorSet.fillNeutral);
    final foreground = selected
        ? context.appColor(AppColorSet.textOnPrimary)
        : context.appColor(AppColorSet.textSecondary);
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusPill),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusPill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Text(label, style: TextStyle(color: foreground)),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final ProfileNotificationItem item;

  @override
  Widget build(BuildContext context) {
    final titleStyle = context.appTypography(AppFontSet.titleSmall).textStyle.copyWith(
          color: context.appColor(AppColorSet.textPrimary),
        );
    final secondaryStyle = context.appTypography(AppFontSet.caption).textStyle.copyWith(
          color: context.appColor(AppColorSet.textSecondary),
        );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.unread
                  ? context.appColor(AppColorSet.fillPrimarySubtle)
                  : context.appColor(AppColorSet.fillNeutral),
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusMd),
              ),
            ),
            child: Center(
              child: Icon(
                _iconFor(item.kind),
                color: item.unread
                    ? context.appColor(AppColorSet.fillPrimary)
                    : context.appColor(AppColorSet.iconSecondary),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(item.title, style: titleStyle)),
                    Text(item.time, style: secondaryStyle),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(item.body, style: secondaryStyle, maxLines: 2),
              ],
            ),
          ),
          if (item.unread) ...[
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: AppSpacing.sm,
              height: AppSpacing.sm,
              decoration: BoxDecoration(
                color: context.appColor(AppColorSet.fillPrimary),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconFor(ProfileNotificationKind kind) {
    return switch (kind) {
      ProfileNotificationKind.system => AppIcons.bell,
      ProfileNotificationKind.interaction => AppIcons.comment,
      ProfileNotificationKind.member => AppIcons.vip,
      ProfileNotificationKind.activity => AppIcons.gift,
    };
  }
}
