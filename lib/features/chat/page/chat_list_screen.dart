import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../utils/app_assets.dart';
import '../controller/chat_controller.dart';
import '../model/chat_insight.dart';
import '../model/chat_state.dart';
import '../page/chat_screen.dart';
import '../widget/chat_visual_header.dart';

enum _ChatFilter { all, unread, group }

/// 会话列表入口：P7-1 视觉优先版（故事环 + 发现同好圈子 + 正在热聊 + 会话行卡）。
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
  int _circleBatch = 0;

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

  String _resolveAvatarUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final value = raw.trim();
    return value.startsWith('http') ? value : '${AppConfig.baseUrl}$value';
  }

  Future<void> _openSession(ChatSessionSummary session) async {
    final controller = context.read<ChatController>();
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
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

  void _openSessionFallback(List<ChatSessionSummary> pool, int index) {
    if (pool.isEmpty) return;
    _openSession(pool[index % pool.length]);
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
    final auth = context.watch<AuthController>();
    final state = context.select<ChatController, ChatState>((c) => c.state);
    final visible = _visibleSessions(state.sessions);
    final visualMode = _query.trim().isEmpty && _filter == _ChatFilter.all;
    final name = auth.nickname?.isNotEmpty == true
        ? auth.nickname!
        : widget.userName;

    return FScaffold(
      childPad: false,
      child: ColoredBox(
        color: context.appColor(AppColorSet.background),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 230,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.appColor(AppColorSet.fillPrimaryTint),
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
                  _topHeader(context, l10n, name, auth.avatarUrl, state),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      11,
                      AppSpacing.lg,
                      0,
                    ),
                    child: _searchBar(context, l10n),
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
      ),
    );
  }

  Widget _searchBar(BuildContext context, AppLocalizations l10n) {
    final hintStyle = context
        .appTypography(AppFontSet.caption)
        .textStyle
        .copyWith(
          color: context.appColor(AppColorSet.textTertiary),
          fontSize: 12,
        );
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: context.appColor(AppColorSet.shadow).withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(
            Icons.search_rounded,
            size: 18,
            color: context.appColor(AppColorSet.textTertiary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              style: context
                  .appTypography(AppFontSet.caption)
                  .textStyle
                  .copyWith(
                    color: context.appColor(AppColorSet.textPrimary),
                    fontSize: 12,
                  ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: l10n.chatSearchHint,
                hintStyle: hintStyle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appColor(AppColorSet.fillPrimary),
              ),
              child: Icon(
                Icons.search_rounded,
                size: 14,
                color: context.appColor(AppColorSet.textOnPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _topHeader(
    BuildContext context,
    AppLocalizations l10n,
    String name,
    String? avatarUrl,
    ChatState state,
  ) {
    final initial = name.isNotEmpty ? name[0] : '?';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 10, AppSpacing.lg, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.chatHomeGreeting(
                    name.isNotEmpty ? name : l10n.chatUnknownUser,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.titleLarge)
                      .textStyle
                      .copyWith(
                        fontSize: 22,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: context.appColor(AppColorSet.textPrimary),
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.chatHomeSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                        fontSize: 12,
                        height: 1.2,
                      ),
                ),
              ],
            ),
          ),
          _BellButton(
            showDot: true,
            onTap: () => _openSelfSecondary(AppRoutes.profileNotifications),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: () => _openSelfSecondary(AppRoutes.profileEdit),
            child: Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appColor(AppColorSet.surface),
                boxShadow: [
                  BoxShadow(
                    color: context
                        .appColor(AppColorSet.shadow)
                        .withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppAvatar(
                initial: initial,
                imageUrl: _resolveAvatarUrl(avatarUrl),
                fallbackAsset: AppAssets.meAvatar,
                diameter: 34,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_MiniPreset> _miniPresets(AppLocalizations l10n) {
    return [
      _MiniPreset(
        cover: AppAssets.groupCovers[1],
        tag: l10n.chatMiniTagEsports,
        title: l10n.chatMiniTitleEsports,
        subtitle: l10n.chatMiniSubEsports,
      ),
      _MiniPreset(
        cover: AppAssets.groupCovers[2],
        tag: l10n.chatMiniTagWeekend,
        title: l10n.chatMiniTitleCoffee,
        subtitle: l10n.chatMiniSubCoffee,
      ),
      _MiniPreset(
        cover: AppAssets.groupCovers[3],
        tag: l10n.chatMiniTagTravel,
        title: l10n.chatMiniTitleTravel,
        subtitle: l10n.chatMiniSubTravel,
      ),
    ];
  }

  Widget _buildFeed(
    BuildContext context,
    ChatState state,
    List<ChatSessionSummary> visible,
    bool visualMode,
    AppLocalizations l10n,
  ) {
    final presets = _miniPresets(l10n);
    final leftMini = presets[_circleBatch % presets.length];
    final rightMini = presets[(_circleBatch + 1) % presets.length];
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (visualMode) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ChatStoryStrip(
                sessions: state.sessions.take(4).toList(),
                userName: widget.userName,
                userAvatarUrl: _resolveAvatarUrl(
                  context.read<AuthController>().avatarUrl,
                ),
                onTapSession: _openSession,
                onTapSelfStatus: () =>
                    _openSelfSecondary(AppRoutes.profileEdit),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.chatFeaturedGroupsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.titleSmall)
                          .textStyle
                          .copyWith(
                            fontSize: 16,
                            height: 24 / 16,
                            fontWeight: FontWeight.w700,
                            color: context.appColor(AppColorSet.textPrimary),
                          ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _filter = _ChatFilter.group),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.chatViewAllAction,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.fillPrimary,
                                ),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                10,
                AppSpacing.lg,
                0,
              ),
              child: ChatFeaturedGroupCard(
                coverAsset: AppAssets.groupCovers[0],
                tagLabel: l10n.chatHotChattingLabel('18'),
                tribeLabel: l10n.chatInterestTribe,
                title: l10n.chatFeaturedDemoTitle,
                subtitle: l10n.chatFeaturedDemoSubtitle,
                onTap: () => _openSessionFallback(state.sessions, _circleBatch),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.chatHotNowTitle,
                      style: context
                          .appTypography(AppFontSet.titleSmall)
                          .textStyle
                          .copyWith(
                            fontSize: 14,
                            height: 22 / 14,
                            fontWeight: FontWeight.w700,
                            color: context.appColor(AppColorSet.textPrimary),
                          ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        setState(() => _circleBatch = (_circleBatch + 1) % 30),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.chatSwitchBatchAction,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: context.appColor(AppColorSet.textMuted),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 12,
                          color: context.appColor(AppColorSet.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                10,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ChatMiniGroupCard(
                      coverAsset: leftMini.cover,
                      tagLabel: leftMini.tag,
                      title: leftMini.title,
                      subtitle: leftMini.subtitle,
                      onTap: () => _openSessionFallback(
                        state.sessions,
                        _circleBatch + 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ChatMiniGroupCard(
                      coverAsset: rightMini.cover,
                      tagLabel: rightMini.tag,
                      title: rightMini.title,
                      subtitle: rightMini.subtitle,
                      onTap: () => _openSessionFallback(
                        state.sessions,
                        _circleBatch + 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  _compactFilterChip(
                    context,
                    label: l10n.chatFilterAll,
                    selected: _filter == _ChatFilter.all,
                    onTap: () => setState(() => _filter = _ChatFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _compactFilterChip(
                    context,
                    label: l10n.chatFilterUnread,
                    selected: _filter == _ChatFilter.unread,
                    onTap: () => setState(() => _filter = _ChatFilter.unread),
                  ),
                  const SizedBox(width: AppSpacing.sm),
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
              visualMode ? 12 : AppSpacing.md,
              AppSpacing.lg,
              bottomInset + AppSpacing.lg,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ChatSessionTile(
                    session: visible[i],
                    thumbAsset:
                        AppAssets.sessionThumbAssets[i %
                            AppAssets.sessionThumbAssets.length],
                    timeLabel: _timeLabel(visible[i]),
                    subtitle: visible[i].lastMessage.trim().isEmpty
                        ? l10n.chatSayHiFallback
                        : visible[i].lastMessage,
                    onTap: () => _openSession(visible[i]),
                  ),
                ),
                childCount: visible.length,
              ),
            ),
          ),
      ],
    );
  }

  String _timeLabel(ChatSessionSummary session) {
    final dateTime = DateTime.tryParse(session.lastAt ?? '')?.toLocal();
    if (dateTime == null) return '';
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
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
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? context.appColor(AppColorSet.fillPrimary)
              : context.appColor(AppColorSet.surface),
          borderRadius: BorderRadius.circular(14),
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
                fontSize: 11,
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
}

class _MiniPreset {
  const _MiniPreset({
    required this.cover,
    required this.tag,
    required this.title,
    required this.subtitle,
  });

  final String cover;
  final String tag;
  final String title;
  final String subtitle;
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.showDot, required this.onTap});

  final bool showDot;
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
          width: 36,
          height: 36,
          child: Stack(
            children: [
              Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 19,
                  color: context.appColor(AppColorSet.textPrimary),
                ),
              ),
              if (showDot)
                Positioned(
                  top: 4,
                  right: 5,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.appColor(AppColorSet.fillDanger),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
