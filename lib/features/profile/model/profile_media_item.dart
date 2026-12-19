enum ProfileMediaTone { primary, info, success, warning }

class ProfileMediaItem {
  const ProfileMediaItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.tag,
    required this.tone,
    this.progress = 0,
    this.isVideo = true,
  });

  final String id;
  final String title;
  final String subtitle;
  final String meta;
  final String tag;
  final ProfileMediaTone tone;
  final int progress;
  final bool isVideo;
}
