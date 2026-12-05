import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import '../../../core/config/app_config.dart';
import 'message_repository.dart';

/// 聊天页唯一数据入口：消息读写、上传与 Socket 地址。
class ChatRepository {
  ChatRepository({MessageRepository? messages})
    : _messages = messages ?? MessageRepository();

  final MessageRepository _messages;

  static String get wsUrl => AppConfig.baseUrl;

  Future<List<types.Message>> fetchMessages() async {
    final dtos = await _messages.fetchDtos();
    return dtos.map(MessageRepository.toUiMessage).toList();
  }

  Future<types.Message> sendMessage({String? text, String? imageUrl}) async {
    final dto = await _messages.send(text: text, imageUrl: imageUrl);
    return MessageRepository.toUiMessage(dto);
  }

  Future<String> uploadImage(String filePath) async =>
      (await _messages.upload(filePath)).imageUrl;

  static types.Message parseIncomingMessage(dynamic json) =>
      MessageRepository.parseUiMessage(json);
}
