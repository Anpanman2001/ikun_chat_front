import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart' hide ChatState;
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_header.dart';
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
      create: (_) =>
          ChatController(userId: userId, userName: userName)..initialize(),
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
        AppHeader(
          title: Text(l10n.chatTitle),
          titleAlignment: Alignment.center,
          trailing: [
            FHeaderAction(
              icon: Icon(
                Icons.auto_awesome,
                size: AppSpacing.lg,
                color: context.appColor(AppColorSet.fillPrimary),
              ),
              onPress: () async {
                final dialogContext = context;
                await controller.loadAiSummary();
                if (!dialogContext.mounted) return;
                final summary = dialogContext
                    .read<ChatController>()
                    .state
                    .aiSummary;
                if (summary == null) return;
                showFDialog<void>(
                  context: dialogContext,
                  builder: (ctx, style, animation) => FDialog(
                    title: Text(l10n.chatAiSummaryTitle),
                    body: Text(summary.summary),
                    actions: [
                      AppButton(
                        label: l10n.commonClose,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                );
              },
            ),
            FHeaderAction(
              icon: Icon(
                Icons.forum_outlined,
                size: AppSpacing.lg,
                color: context.appColor(AppColorSet.iconSecondary),
              ),
              onPress: () async {
                final dialogContext = context;
                await controller.loadSessions();
                if (!dialogContext.mounted) return;
                final sessions = dialogContext
                    .read<ChatController>()
                    .state
                    .sessions;
                showFDialog<void>(
                  context: dialogContext,
                  builder: (ctx, style, animation) => FDialog(
                    title: Text(l10n.chatSessionsTitle),
                    body: SizedBox(
                      width: double.maxFinite,
                      child: Material(
                        type: MaterialType.transparency,
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: sessions.length,
                          itemBuilder: (_, i) => ListTile(
                            title: Text(sessions[i].username),
                            subtitle: Text(sessions[i].lastMessage),
                            trailing: sessions[i].unread > 0
                                ? AppBadge(label: '${sessions[i].unread}')
                                : null,
                            onTap: () {
                              dialogContext
                                  .read<ChatController>()
                                  .markSessionRead(sessions[i].userId);
                              Navigator.of(ctx).pop();
                            },
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      AppButton(
                        label: l10n.commonClose,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                );
              },
            ),
            FHeaderAction(
              icon: Icon(
                FIcons.circle,
                size: AppSpacing.md,
                color: state.connected
                    ? context.appColor(AppColorSet.success)
                    : context.appColor(AppColorSet.warning),
              ),
              onPress: () {
                showFToast(
                  context: context,
                  title: Text(
                    state.connected
                        ? l10n.chatConnectionConnected
                        : l10n.chatConnectionDisconnected,
                  ),
                );
              },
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
