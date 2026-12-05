// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessageDto(
      id: _stringFromJson(json['id']),
      text: json['text'] as String?,
      imageUrl: json['image_url'] as String?,
      userId: _stringFromJson(json['user_id']),
      userName: _stringFromJson(json['user_name']),
      senderNickname: json['sender_nickname'] as String?,
      senderAvatar: json['sender_avatar'] as String?,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$ChatMessageDtoToJson(_ChatMessageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'text': instance.text,
      'image_url': instance.imageUrl,
      'user_id': instance.userId,
      'user_name': instance.userName,
      'sender_nickname': instance.senderNickname,
      'sender_avatar': instance.senderAvatar,
      'created_at': instance.createdAt,
    };
