import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_date_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_search_bar.dart';
import '../controller/chat_controller.dart';
import '../model/chat_insight.dart';
import '../model/chat_state.dart';
import '../page/chat_screen.dart';

enum _ChatFilter { all, unread, group }

/// 会话列表入口：对应设计稿 P0-3。
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  final String userId;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ChatController(userId: userId, userName: userName)..loadSessions(),
      child: const ChatListView(),
    );
  }
}

class ChatListView extends StatefulWidget {
  const ChatListView({super.key});

  @override
  State<ChatListView> createState() => _ChatListViewState();
}

class _ChatListViewState extends State<ChatListView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _ChatFilter _filter = _ChatFilter.all;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (_searchController.text != _query) {
        setState(() => _query = _searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.select<ChatController, ChatState>((c) => c.state);

    return FScaffold(
      childPad: false,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: AppSearchBar(
                compact: true,
                hintText: l10n.chatSearchHint,
                controller: _searchController,
              ),
            ),
            _filters(context, state.sessions, l10n),
            Expanded(
              child: state.sessions.isEmpty
                  ? Center(
                      child: Text(
                        l10n.chatNoSessions,
                        style: context
                            .appTypography(AppFontSet.bodySmall)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.textTertiary),
                            ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      itemCount: _visibleSessions(state.sessions).length,
                      itemBuilder: (_, i) => _sessionCard(
                        context,
                        _visibleSessions(state.sessions)[i],
                        l10n,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filters(
    BuildContext context,
    List<ChatSessionSummary> sessions,
    AppLocalizations l10n,
  ) {
    final items = [
      (_ChatFilter.all, l10n.chatFilterAll, sessions.length),
      (
        _ChatFilter.unread,
        l10n.chatFilterUnread,
        sessions.where((s) => s.unread > 0).length,
      ),
      (
        _ChatFilter.group,
        l10n.chatFilterGroup,
        sessions.where((s) => s.username.contains('群')).length,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs / 2,
      ),
      child: Row(
        children: [
          for (final item in items) ...[
            GestureDetector(
              onTap: () => setState(() => _filter = item.$1),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: _filter == item.$1
                      ? context.appColor(AppColorSet.fillPrimarySubtle)
                      : context.appColor(AppColorSet.fillNeutral),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusSm),
                  ),
                ),
                child: Text(
                  '${item.$2} ${item.$3}',
                  style: context
                      .appTypography(AppFontSet.labelSmall)
                      .textStyle
                      .copyWith(
                        color: _filter == item.$1
                            ? context.appColor(AppColorSet.fillPrimary)
                            : context.appColor(AppColorSet.textSecondary),
                        fontWeight: _filter == item.$1
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }

  List<ChatSessionSummary> _visibleSessions(List<ChatSessionSummary> sessions) {
    final query = _query.trim().toLowerCase();
    return sessions.where((session) {
      if (_filter == _ChatFilter.unread && session.unread <= 0) return false;
      if (_filter == _ChatFilter.group && !session.username.contains('群')) {
        return false;
      }
      if (query.isEmpty) return true;
      return session.username.toLowerCase().contains(query) ||
          session.lastMessage.toLowerCase().contains(query);
    }).toList();
  }

  Widget _sessionCard(
    BuildContext context,
    ChatSessionSummary session,
    AppLocalizations l10n,
  ) {
    final dateTime = DateTime.tryParse(session.lastAt ?? '');
    final time = dateTime == null
        ? ''
        : appShortDate(dateTime, l10n.localeName);
    final isGroup = session.username.contains('群');

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      onTap: () async {
        await context.read<ChatController>().markSessionRead(session.userId);
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: ChatScreen(
                userId: session.userId.toString(),
                userName: session.username,
              ),
            ),
          ),
        );
      },
      child: Row(
        children: [
          AppAvatar(
            initial: session.username.isEmpty ? '?' : session.username[0],
            size: AppAvatarSize.medium,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        session.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.titleSmall)
                            .textStyle
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      time,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textTertiary),
                          ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    if (isGroup)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: AppBadge(
                          label: l10n.chatFilterGroup,
                          tone: AppColorSet.info,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        session.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.bodySmall)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textSecondary,
                              ),
                            ),
                      ),
                    ),
                    if (session.unread > 0)
                      AppBadge(
                        label: '${session.unread}',
                        tone: AppColorSet.fillDanger,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
