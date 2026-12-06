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
  });

  final int userId;
  final String username;
  final String lastMessage;
  final String? lastAt;
  final int unread;

  factory ChatSessionSummary.fromJson(Map<String, dynamic> json) =>
      ChatSessionSummary(
        userId: (json['userId'] as num?)?.toInt() ?? 0,
        username: json['username'] as String? ?? '',
        lastMessage: json['lastMessage'] as String? ?? '',
        lastAt: json['lastAt'] as String?,
        unread: (json['unread'] as num?)?.toInt() ?? 0,
      );
}
