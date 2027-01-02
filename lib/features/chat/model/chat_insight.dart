class AiSummary {
  const AiSummary({required this.summary, required this.messageCount});

  final String summary;
  final int messageCount;

  factory AiSummary.fromJson(Map<String, dynamic> json) => AiSummary(
    summary: json['summary'] as String? ?? '',
    messageCount: (json['messageCount'] as num?)?.toInt() ?? 0,
  );
}

class ChatSessionSummary {
  const ChatSessionSummary({
    required this.userId,
    required this.username,
    required this.lastMessage,
    required this.lastAt,
    required this.unread,
    this.avatarUrl = '',
  });

  final int userId;
  final String username;
  final String lastMessage;
  final String? lastAt;
  final int unread;
  final String avatarUrl;

  factory ChatSessionSummary.fromJson(Map<String, dynamic> json) {
    final rawUserId = json['user_id'] ?? json['userId'];
    final userId = num.tryParse('${rawUserId ?? ''}')?.toInt() ?? 0;
    return ChatSessionSummary(
      userId: userId,
      username: json['username'] as String? ?? '',
      lastMessage:
          (json['last_message'] ?? json['lastMessage']) as String? ?? '',
      lastAt: (json['last_at'] ?? json['lastAt']) as String?,
      unread: (json['unread'] as num?)?.toInt() ?? 0,
      avatarUrl: (json['avatar_url'] ?? json['avatarUrl']) as String? ?? '',
    );
  }
}
