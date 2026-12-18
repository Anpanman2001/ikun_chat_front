class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.category,
    required this.coverUrl,
    required this.videoUrl,
    required this.author,
    required this.authorAvatar,
    required this.durationSeconds,
    required this.playCount,
    required this.danmakuCount,
    this.likeCount = 0,
    this.coinCount = 0,
    this.favoriteCount = 0,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String category;
  final String? coverUrl;
  final String videoUrl;
  final String author;
  final String? authorAvatar;
  final int durationSeconds;
  final int playCount;
  final int danmakuCount;
  final int likeCount;
  final int coinCount;
  final int favoriteCount;
  final DateTime? createdAt;

  factory VideoItem.fromJson(Map<String, dynamic> json) => VideoItem(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    category: json['category'] as String? ?? 'recommend',
    coverUrl: json['cover_url'] as String? ?? json['coverUrl'] as String?,
    videoUrl: json['video_url'] as String? ?? json['videoUrl'] as String? ?? '',
    author: json['author'] as String? ?? '',
    authorAvatar:
        json['author_avatar'] as String? ?? json['authorAvatar'] as String?,
    durationSeconds:
        (json['duration_seconds'] as num?)?.toInt() ??
        (json['durationSeconds'] as num?)?.toInt() ??
        0,
    playCount:
        (json['play_count'] as num?)?.toInt() ??
        (json['playCount'] as num?)?.toInt() ??
        0,
    danmakuCount:
        (json['danmaku_count'] as num?)?.toInt() ??
        (json['danmakuCount'] as num?)?.toInt() ??
        0,
    likeCount:
        (json['like_count'] as num?)?.toInt() ??
        (json['likeCount'] as num?)?.toInt() ??
        0,
    coinCount:
        (json['coin_count'] as num?)?.toInt() ??
        (json['coinCount'] as num?)?.toInt() ??
        0,
    favoriteCount:
        (json['favorite_count'] as num?)?.toInt() ??
        (json['favoriteCount'] as num?)?.toInt() ??
        0,
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'] as String)
        : null,
  );

  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get playLabel => _compact(playCount);
  String get danmakuLabel => _compact(danmakuCount);
  String get likeLabel => _compact(likeCount);
  String get coinLabel => _compact(coinCount);
  String get favoriteLabel => _compact(favoriteCount);

  static String _compact(int value) {
    if (value >= 10000) return '${(value / 10000).toStringAsFixed(1)}万';
    return value.toString();
  }
}
