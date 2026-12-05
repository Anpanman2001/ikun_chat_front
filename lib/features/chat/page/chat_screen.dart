import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart' hide ChatState;
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/widgets/error_state.dart';
import '../controller/chat_controller.dart';
import '../model/chat_state.dart';
import '../widget/chat_composer.dart';

/// 聊天页入口：注入 Controller 并触发首次加载。
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key, required this.userId, required this.userName});

  final String userId;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ChatController(
        userId: userId,
        userName: userName,
      )..initialize(),
      child: const ChatView(),
    );
  }
}

/// 聊天页视图：只读 Controller 的 State / ViewModel，负责 UI 与事件转发。
class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  void _syncMessages(ChatState state) {
    final actionError = state.actionError;
    if (actionError == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<ChatController>();
      if (controller.state.actionError == actionError) {
        showFToast(
          context: context,
          variant: FToastVariant.destructive,
          title: Text(actionError),
        );
        controller.clearActionError();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<ChatController>();
    final state = controller.state;
    _syncMessages(state);

    if (controller.showLoading) {
      return const Center(child: FCircularProgress());
    }

    return Column(
      children: [
        FHeader.nested(
          title: Text(l10n.chatTitle),
          titleAlignment: Alignment.center,
          suffixes: [
            FHeaderAction(
              icon: Icon(
                FIcons.circle,
                size: _Constants.statusIconSize,
                color: state.connected ? Colors.green : Colors.orange,
              ),
              onPress: () {},
            ),
          ],
        ),
        Expanded(
          child: controller.showLoadError
              ? ErrorState(
                  message: state.errorMessage!,
                  onRetry: controller.retry,
                )
              : Chat(
                  messages: state.messages,
                  onSendPressed: (message) => controller.sendText(message.text),
                  onAttachmentPressed: controller.sendImage,
                  user: controller.currentUser,
                  showUserAvatars: true,
                  showUserNames: true,
                  customBottomWidget: ChatComposer(
                    data: controller.composerData,
                    onSubmit: controller.sendText,
                    onAttach: controller.sendImage,
                  ),
                ),
        ),
      ],
    );
  }
}

abstract class _Constants {
  static const double statusIconSize = 12;
}
