import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';
part 'chat_message.g.dart';

String _stringFromJson(dynamic value) => value?.toString() ?? '';

/// 服务端消息 DTO，HTTP 与 Socket.IO 共用同一份解析。
@freezed
abstract class ChatMessageDto with _$ChatMessageDto {
  const ChatMessageDto._();

  const factory ChatMessageDto({
    @JsonKey(fromJson: _stringFromJson) required String id,
    String? text,
    @JsonKey(name: 'image_url') String? imageUrl,
    @JsonKey(name: 'user_id', fromJson: _stringFromJson) required String userId,
    @JsonKey(name: 'user_name', fromJson: _stringFromJson)
    required String userName,
    @JsonKey(name: 'sender_nickname') String? senderNickname,
    @JsonKey(name: 'sender_avatar') String? senderAvatar,
    @JsonKey(name: 'created_at') required String createdAt,
  }) = _ChatMessageDto;

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);

  DateTime get createdAtTime =>
      DateTime.tryParse(createdAt) ?? DateTime.fromMillisecondsSinceEpoch(0);
}
