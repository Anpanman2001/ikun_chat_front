import 'package:chatfront/core/network/api_result.dart';
import 'package:chatfront/features/chat/service/message_repository.dart';
import 'package:chatfront/models/chat_message.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_test/flutter_test.dart';

ChatMessageDto _dto(String id, String text, String createdAt) => ChatMessageDto(
  id: id,
  text: text,
  userId: '7',
  userName: 'tester',
  createdAt: createdAt,
);

void main() {
  test('消息按时间倒序排列', () {
    final sorted = MessageRepository.sortNewestFirst([
      _dto('1', 'old', '2026-12-05T17:18:00'),
      _dto('2', 'new', '2026-12-05T17:18:12'),
    ]);

    expect(sorted.map((e) => e.id).toList(), ['2', '1']);
  });

  test('文本消息转换为 UI 消息', () {
    final message = MessageRepository.toUiMessage(
      _dto('3', 'hello', '2026-12-05T17:18:12'),
    );

    expect(message, isA<types.TextMessage>());
    expect((message as types.TextMessage).text, 'hello');
    expect(message.author.id, '7');
  });

  test('相对图片路径转换为绝对地址', () {
    expect(
      MessageRepository.absoluteUrl('/uploads/a.png'),
      endsWith('/uploads/a.png'),
    );
    expect(MessageRepository.absoluteUrl(null), isNull);
  });

  test('ApiResult.when 区分成功与失败', () {
    const ApiResult<int> success = ApiSuccess(7);
    const ApiResult<int> failure = ApiFailure('出错了', statusCode: 500);

    expect(success.when(success: (v) => v, failure: (_, _) => -1), 7);
    expect(
      failure.when(success: (_) => 0, failure: (status, message) => status),
      500,
    );
  });
}
