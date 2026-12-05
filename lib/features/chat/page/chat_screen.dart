import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../uikit/widgets/error_state.dart';
import '../controller/chat_controller.dart';

/// 聊天页入口：只负责创建并注入 Controller。
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.userId, required this.userName});

  final String userId;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ChatController(userId: userId, userName: userName)..initialize(),
      child: const ChatView(),
    );
  }
}

/// 聊天页视图：只处理 UI 与事件转发，状态由 ChatController 提供。
class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ChatController>().onActionError = _showError;
  }

  void _showError(String message) {
    if (!mounted) return;
    showFToast(
      context: context,
      variant: FToastVariant.destructive,
      title: Text(message),
    );
  }

  void _submit() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatController>().sendText(text);
    _inputController.clear();
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ChatController>();

    if (!controller.initialized) {
      return const Center(child: FCircularProgress());
    }

    return Column(
      children: [
        FHeader.nested(
          title: const Text('聊天室'),
          titleAlignment: Alignment.center,
          suffixes: [
            FHeaderAction(
              icon: Icon(
                FIcons.circle,
                size: 12,
                color: controller.connected ? Colors.green : Colors.orange,
              ),
              onPress: () {},
            ),
          ],
        ),
        Expanded(
          child: controller.errorMessage != null && controller.messages.isEmpty
              ? ErrorState(
                  message: controller.errorMessage!,
                  onRetry: controller.retry,
                )
              : Chat(
                  messages: controller.messages,
                  onSendPressed: (message) => controller.sendText(message.text),
                  onAttachmentPressed: controller.sendImage,
                  user: controller.currentUser,
                  showUserAvatars: true,
                  showUserNames: true,
                  customBottomWidget: SizedBox(
                    height: 50,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.image_outlined),
                          onPressed: controller.isUploading
                              ? null
                              : controller.sendImage,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            maxLines: 1,
                            minLines: 1,
                            decoration: InputDecoration(
                              hintText: '输入消息...',
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
