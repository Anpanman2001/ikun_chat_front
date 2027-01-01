import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_search_bar.dart';
import '../../../utils/app_assets.dart';
import '../controller/chat_controller.dart';
import '../model/chat_insight.dart';
import '../model/chat_state.dart';
import '../page/chat_screen.dart';
import '../widget/chat_visual_header.dart';

enum _ChatFilter { all, unread, group }

/// 会话列表入口：P7 视觉优先版（氛围 Header + 故事环 + 群聊封面卡 + 会话列表）。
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
      child: ChatListView(userId: userId, userName: userName),
    );
  }
}

class ChatListView extends StatefulWidget {
  const ChatListView({super.key, this.userId = '', this.userName = ''});

  final String userId;
  final String userName;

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

  Future<void> _openSession(ChatSessionSummary session) async {
    final controller = context.read<ChatController>();
    final navigator = Navigator.of(context);
    await controller.markSessionRead(session.userId);
    if (!mounted) return;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: ChatScreen(
            userId: session.userId.toString(),
            userName: session.username,
          ),
        ),
      ),
    );
  }

  void _openSelfSecondary(String route) {
    if (widget.userId.isEmpty || widget.userName.isEmpty) return;
    Navigator.of(context).pushNamed(
      route,
      arguments: ProfileRouteArgs(
        userId: widget.userId,
        userName: widget.userName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.select<ChatController, ChatState>((c) => c.state);
    final visible = _visibleSessions(state.sessions);
    final visualMode = _query.trim().isEmpty && _filter == _ChatFilter.all;

    return FScaffold(
      childPad: false,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 260,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColor(AppColorSet.brandWash),
                    context
                        .appColor(AppColorSet.background)
                        .withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _topHeader(context, l10n),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusMd),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: context
                              .appColor(AppColorSet.fillPrimaryStrong)
                              .withValues(alpha: 0.08),
                          blurRadius: AppSpacing.lg,
                          offset: const Offset(0, AppSpacing.xs),
                        ),
                      ],
                    ),
                    child: AppSearchBar(
                      hintText: l10n.chatSearchHint,
                      controller: _searchController,
                    ),
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: context.read<ChatController>().loadSessions,
                    child: _buildFeed(
                      context,
                      state,
                      visible,
                      visualMode,
                      l10n,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topHeader(BuildContext context, AppLocalizations l10n) {
    final initial = widget.userName.isNotEmpty ? widget.userName[0] : '?';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chatHomeGreeting(
                    widget.userName.isNotEmpty
                        ? widget.userName
                        : l10n.chatUnknownUser,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.titleLarge)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  l10n.chatHomeSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _CircleIconButton(
            icon: AppIcons.bell,
            onTap: () => _openSelfSecondary(AppRoutes.profileNotifications),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () => _openSelfSecondary(AppRoutes.profileEdit),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appColor(AppColorSet.surface),
                boxShadow: [
                  BoxShadow(
                    color: context.appColor(AppColorSet.shadow),
                    blurRadius: AppSpacing.sm,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppAvatar(initial: initial, diameter: 34),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed(
    BuildContext context,
    ChatState state,
    List<ChatSessionSummary> visible,
    bool visualMode,
    AppLocalizations l10n,
  ) {
    final groups = state.sessions
        .where((s) => s.username.contains('群'))
        .toList();
    final pool = groups.isNotEmpty ? groups : state.sessions;
    final featured = visualMode && pool.isNotEmpty ? pool.first : null;
    final minis = visualMode
        ? pool.skip(1).take(2).toList()
        : <ChatSessionSummary>[];
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (visualMode && state.sessions.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: ChatStoryStrip(
                sessions: state.sessions.take(6).toList(),
                onTapSession: _openSession,
              ),
            ),
          ),
        if (featured != null) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: _SectionTitle(title: l10n.chatFeaturedGroupsTitle),
            ),
          ),
          SliverToBoxAdapter(
            child: ChatFeaturedGroupCard(
              session: featured,
              coverAsset: AppAssets.groupCovers[0],
              onTap: () => _openSession(featured),
            ),
          ),
        ],
        if (minis.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ChatMiniGroupCard(
                      session: minis[0],
                      coverAsset: AppAssets.groupCovers[1],
                      onTap: () => _openSession(minis[0]),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: minis.length > 1
                        ? ChatMiniGroupCard(
                            session: minis[1],
                            coverAsset: AppAssets.groupCovers[2],
                            onTap: () => _openSession(minis[1]),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SectionTitle(title: l10n.chatRecentChatsTitle),
                ),
                _compactFilterChip(
                  context,
                  label: l10n.chatFilterAll,
                  selected: _filter == _ChatFilter.all,
                  onTap: () => setState(() => _filter = _ChatFilter.all),
                ),
                const SizedBox(width: AppSpacing.xs),
                _compactFilterChip(
                  context,
                  label: l10n.chatFilterUnread,
                  selected: _filter == _ChatFilter.unread,
                  onTap: () => setState(() => _filter = _ChatFilter.unread),
                ),
                const SizedBox(width: AppSpacing.xs),
                _compactFilterChip(
                  context,
                  label: l10n.chatFilterGroup,
                  selected: _filter == _ChatFilter.group,
                  onTap: () => setState(() => _filter = _ChatFilter.group),
                ),
              ],
            ),
          ),
        ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl * 2),
              child: Center(
                child: Text(
                  _query.trim().isNotEmpty || _filter != _ChatFilter.all
                      ? l10n.chatSearchNoResults
                      : l10n.chatNoSessions,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              bottomInset + AppSpacing.lg,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _sessionCard(context, visible[i], l10n),
                ),
                childCount: visible.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _compactFilterChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        decoration: BoxDecoration(
          color: selected
              ? context.appColor(AppColorSet.fillPrimary)
              : context.appColor(AppColorSet.surface),
          borderRadius: BorderRadius.circular(
            context.appShape(AppShapeSet.radiusPill),
          ),
        ),
        child: Text(
          label,
          style: context
              .appTypography(AppFontSet.caption)
              .textStyle
              .copyWith(
                color: context.appColor(
                  selected
                      ? AppColorSet.textOnPrimary
                      : AppColorSet.textSecondary,
                ),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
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

    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openSession(session),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              AppAvatar(
                initial: session.username.isEmpty ? '?' : session.username[0],
              ),
              const SizedBox(width: AppSpacing.md),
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
                                color: context.appColor(
                                  AppColorSet.textTertiary,
                                ),
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        if (isGroup)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.xs,
                            ),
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
                        if (session.unread > 0) ...[
                          const SizedBox(width: AppSpacing.xs),
                          AppBadge(
                            label: '${session.unread}',
                            tone: AppColorSet.fillDanger,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context
          .appTypography(AppFontSet.titleSmall)
          .textStyle
          .copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appColor(AppColorSet.surface).withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            size: 18,
            color: context.appColor(AppColorSet.textPrimary),
          ),
        ),
      ),
    );
  }
}
