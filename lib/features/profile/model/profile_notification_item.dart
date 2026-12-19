enum ProfileNotificationKind { system, interaction, member, activity }

class ProfileNotificationItem {
  const ProfileNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.kind,
    this.unread = false,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final ProfileNotificationKind kind;
  final bool unread;

  ProfileNotificationItem copyWith({bool? unread}) {
    return ProfileNotificationItem(
      id: id,
      title: title,
      body: body,
      time: time,
      kind: kind,
      unread: unread ?? this.unread,
    );
  }
}
