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
}
