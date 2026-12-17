import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart' hide ChatState;
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../uikit/widgets/app_search_bar.dart';
import '../../../uikit/widgets/app_stat_tile.dart';
import '../../../uikit/widgets/app_status_dot.dart';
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
  final TextEditingController _searchController = TextEditingController();
  String _sessionQuery = '';
  bool _sessionsRequested = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final query = _searchController.text;
      if (query != _sessionQuery) setState(() => _sessionQuery = query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
                    body: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppBadge(
                          label: l10n.chatAiSummaryTitle,
                          tone: AppColorSet.fillInfo,
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Text(summary.summary),
                        SizedBox(height: AppSpacing.sm),
                        AppStatTile(
                          label: l10n.chatAiSummaryTitle,
                          value: '${summary.messageCount}',
                          icon: Icons.forum_outlined,
                        ),
                      ],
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
                AppIcons.messageCenter,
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
                          itemBuilder: (_, i) {
                            final session = sessions[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: AppCard(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                showShadow: false,
                                onTap: () {
                                  dialogContext
                                      .read<ChatController>()
                                      .markSessionRead(session.userId);
                                  Navigator.of(ctx).pop();
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        AppStatusDot(
                                          tone: session.unread > 0
                                              ? AppStatusTone.warning
                                              : AppStatusTone.success,
                                          size: AppSpacing.sm,
                                        ),
                                        SizedBox(width: AppSpacing.xs),
                                        Expanded(
                                          child: Text(
                                            session.username,
                                            style: context
                                                .appTypography(AppFontSet.titleSmall)
                                                .textStyle,
                                          ),
                                        ),
                                        if (session.unread > 0)
                                          AppBadge(
                                            label: '${session.unread}',
                                            tone: AppColorSet.fillDanger,
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: AppSpacing.xs),
                                    Text(
                                      session.lastMessage,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context
                                          .appTypography(AppFontSet.caption)
                                          .textStyle
                                          .copyWith(
                                            color: context.appColor(
                                              AppColorSet.textSecondary,
                                            ),
                                          ),
                                    ),
                                    if (session.lastAt != null)
                                      Text(
                                        session.lastAt!,
                                        style: context
                                            .appTypography(AppFontSet.overline)
                                            .textStyle
                                            .copyWith(
                                              color: context.appColor(
                                                AppColorSet.textTertiary,
                                              ),
                                            ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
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
              icon: AppStatusDot(
                tone: state.connected
                    ? AppStatusTone.success
                    : AppStatusTone.warning,
                size: AppSpacing.md,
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
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: AppSearchBar(
            compact: true,
            hintText: l10n.chatSearchHint,
            controller: _searchController,
            onChanged: (value) {
              if (value.trim().isNotEmpty && !_sessionsRequested) {
                _sessionsRequested = true;
                controller.loadSessions();
              }
            },
          ),
        ),
        if (_sessionQuery.trim().isNotEmpty)
          Expanded(child: _sessionResults(context, controller, l10n))
        else
          Expanded(
            child: controller.showLoadError
                ? ErrorState(
                    message: state.errorMessage!,
                    onRetry: controller.retry,
                  )
                : Chat(
                    messages: state.messages,
                    onSendPressed: (message) =>
                        controller.sendText(message.text),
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

  Widget _sessionResults(
    BuildContext context,
    ChatController controller,
    AppLocalizations l10n,
  ) {
    final query = _sessionQuery.trim().toLowerCase();
    final results = controller.state.sessions.where((session) {
      return session.username.toLowerCase().contains(query) ||
          session.lastMessage.toLowerCase().contains(query);
    }).toList();

    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.chatSearchNoResults,
          style: context.appTypography(AppFontSet.bodySmall).textStyle.copyWith(
                color: context.appColor(AppColorSet.textTertiary),
              ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: results.length,
      itemBuilder: (_, i) {
        final session = results[i];
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs / 2,
          ),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            showShadow: false,
            onTap: () {
              controller.markSessionRead(session.userId);
              _searchController.clear();
              FocusScope.of(context).unfocus();
            },
            child: Row(
              children: [
                AppStatusDot(
                  tone: session.unread > 0
                      ? AppStatusTone.warning
                      : AppStatusTone.success,
                  size: AppSpacing.sm,
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography(AppFontSet.titleSmall).textStyle,
                      ),
                      SizedBox(height: AppSpacing.xs / 2),
                      Text(
                        session.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography(AppFontSet.caption).textStyle.copyWith(
                              color: context.appColor(AppColorSet.textSecondary),
                            ),
                      ),
                    ],
                  ),
                ),
                if (session.unread > 0)
                  AppBadge(
                    label: '${session.unread}',
                    tone: AppColorSet.fillDanger,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
