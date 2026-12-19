import 'package:chatfront/core/localization/app_l10n.dart';
import 'package:chatfront/features/profile/model/profile_notification_item.dart';

class ProfileNotificationsRepository {
  Future<List<ProfileNotificationItem>> fetchNotifications() async {
    final l10n = AppL10n.require;
    return [
      ProfileNotificationItem(
        id: 'system-1',
        title: l10n.profileNotificationSystemTitle,
        body: l10n.profileNotificationSystemBody,
        time: l10n.profileNotificationTimeJustNow,
        kind: ProfileNotificationKind.system,
        unread: true,
      ),
      ProfileNotificationItem(
        id: 'interaction-1',
        title: l10n.profileNotificationInteractionTitle,
        body: l10n.profileNotificationInteractionBody,
        time: l10n.profileNotificationTimeMinutes(10),
        kind: ProfileNotificationKind.interaction,
        unread: true,
      ),
      ProfileNotificationItem(
        id: 'member-1',
        title: l10n.profileNotificationMemberTitle,
        body: l10n.profileNotificationMemberBody,
        time: l10n.profileNotificationTimeYesterday,
        kind: ProfileNotificationKind.member,
      ),
      ProfileNotificationItem(
        id: 'activity-1',
        title: l10n.profileNotificationActivityTitle,
        body: l10n.profileNotificationActivityBody,
        time: l10n.profileNotificationTimeMonday,
        kind: ProfileNotificationKind.activity,
        unread: true,
      ),
    ];
  }
}
