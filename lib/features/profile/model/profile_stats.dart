class ProfileStats {
  const ProfileStats({required this.bestScore, required this.rank});

  final int bestScore;
  final int rank;

  factory ProfileStats.fromJson(Map<String, dynamic> json) => ProfileStats(
    bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
    rank: (json['rank'] as num?)?.toInt() ?? 0,
  );
}
