import 'package:chatfront/features/chat/model/chat_insight.dart';
import 'package:chatfront/models/chat_message.dart';
import 'package:chatfront/models/game_score.dart';
import 'package:chatfront/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UserModel 解析数字 id 与 snake_case 字段', () {
    final user = UserModel.fromJson({
      'id': 42,
      'username': 'tester',
      'nickname': '测试用户',
      'avatar_url': null,
    });

    expect(user.id, '42');
    expect(user.username, 'tester');
    expect(user.avatarUrl, isNull);
  });

  test('GameScore 解析并保留奖牌逻辑', () {
    final score = GameScore.fromJson({
      'rank': 1,
      'user_id': 7,
      'nickname': '玩家',
      'score': 99,
    });

    expect(score.userId, '7');
    expect(score.isFirst, isTrue);
    expect(score.medalEmoji, '🥇');
  });

  test('ChatMessageDto 兼容 7 位小数时间戳', () {
    final dto = ChatMessageDto.fromJson({
      'id': 12,
      'text': 'hello',
      'user_id': '7',
      'user_name': 'tester',
      'sender_nickname': '昵称',
      'sender_avatar': '/uploads/a.png',
      'created_at': '2026-12-05T17:18:00.228507',
    });

    expect(dto.id, '12');
    expect(dto.createdAtTime.year, 2026);
    expect(dto.createdAtTime.millisecond, 228);
    expect(dto.createdAtTime.microsecondsSinceEpoch % 1000000, 228507);
  });

  test('ChatSessionSummary 解析 snake_case 会话字段与 avatar_url', () {
    final session = ChatSessionSummary.fromJson({
      'user_id': 15,
      'username': '用户5739',
      'last_message': '你好',
      'last_at': '2026-12-20T23:26:41.173196',
      'unread': 2,
      'avatar_url': '/uploads/a.jpg',
    });

    expect(session.userId, 15);
    expect(session.username, '用户5739');
    expect(session.lastMessage, '你好');
    expect(session.lastAt, '2026-12-20T23:26:41.173196');
    expect(session.unread, 2);
    expect(session.avatarUrl, '/uploads/a.jpg');
  });

  test('ChatSessionSummary 兼容驼峰字段且头像默认空串', () {
    final session = ChatSessionSummary.fromJson({
      'userId': '7',
      'username': 'tester',
      'lastMessage': 'hi',
      'lastAt': null,
      'unread': 0,
      'avatar_url': null,
    });

    expect(session.userId, 7);
    expect(session.lastMessage, 'hi');
    expect(session.avatarUrl, '');
  });
}
