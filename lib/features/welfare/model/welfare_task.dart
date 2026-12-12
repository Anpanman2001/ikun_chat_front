class WelfareTask {
  const WelfareTask({
    required this.id,
    required this.title,
    required this.points,
    required this.claimed,
  });

  final String id;
  final String title;
  final int points;
  final bool claimed;

  factory WelfareTask.fromJson(Map<String, dynamic> json) => WelfareTask(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? '',
    points: (json['points'] as num?)?.toInt() ?? 0,
    claimed: json['claimed'] as bool? ?? false,
  );
}
