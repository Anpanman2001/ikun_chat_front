import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/config/app_config.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../core/utils/app_logger.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_card.dart';
import '../model/video_item.dart';
import '../service/video_repository.dart';

/// 视频播放页参数。
class VideoPlayerRouteArgs {
  const VideoPlayerRouteArgs({
    required this.video,
    this.related = const [],
  });

  final VideoItem video;
  final List<VideoItem> related;
}

/// 视频播放页。
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({
    super.key,
    required this.video,
    this.related = const [],
  });

  final VideoItem video;
  final List<VideoItem> related;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  final _repository = VideoRepository();
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _fullScreenOpened = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    VideoPlayerController? pending;
    try {
      final video = await _repository.fetchPlayInfo(widget.video.id);
      final url = video.videoUrl.startsWith('http')
          ? video.videoUrl
          : '${AppConfig.baseUrl}${video.videoUrl}';
      pending = VideoPlayerController.networkUrl(Uri.parse(url));
      await pending.initialize();
      if (!mounted) {
        await pending.dispose();
        return;
      }
      _controller = pending;
      pending = null;
      setState(() {
        _loading = false;
      });
      await _controller!.play();
      AnalyticsService.instance.event(AnalyticsEvents.videoPlay, {
        'video_id': widget.video.id,
      });
    } catch (e) {
      await pending?.dispose();
      AppLogger.error('VideoPlayer', '播放初始化失败', e);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppL10n.require.videoPlayerLoadFailed;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    if (_fullScreenOpened) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      type: MaterialType.transparency,
      child: FScaffold(
        childPad: false,
        child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _hero(context, l10n),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: _infoCard(context, l10n),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: _actionCard(context, l10n),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _related(context, l10n),
              ),
              SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _hero(BuildContext context, AppLocalizations l10n) {
    return AspectRatio(
      aspectRatio: 2,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: context.appColor(AppColorSet.iconPrimary)),
          Positioned.fill(child: _player(context)),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.appColor(AppColorSet.overlayScrim),
                  context.appColor(AppColorSet.transparent),
                ],
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: context.appColor(AppColorSet.iconOnPrimary),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    widget.video.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context
                        .appTypography(AppFontSet.title)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textOnPrimary),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
          ),
          if (!_loading && _error == null && _controller != null)
            Center(
              child: ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: _controller!,
                builder: (context, value, _) => IconButton(
                  iconSize: AppSpacing.xxl * 2,
                  tooltip: value.isPlaying
                      ? l10n.videoPause
                      : l10n.videoPlay,
                  icon: Icon(
                    value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: context.appColor(AppColorSet.iconOnPrimary),
                  ),
                  onPressed: () => value.isPlaying
                      ? _controller!.pause()
                      : _controller!.play(),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _VideoControls(
              controller: _controller,
              isFullscreen: false,
              onToggleFullscreen: _controller == null ? null : _openFullScreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(BuildContext context, AppLocalizations l10n) {
    final video = widget.video;
    final published = video.createdAt == null
        ? ''
        : ' · ${appShortDate(video.createdAt!, l10n.localeName)}';
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            video.title,
            maxLines: 2,
            style: context
                .appTypography(AppFontSet.titleSmall)
                .textStyle
                .copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            '${video.author}$published',
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            l10n.videoStatsLine(
              video.playLabel,
              video.danmakuLabel,
              video.likeLabel,
            ),
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
          SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              AppBadge(
                label: l10n.videoCategoryLabel(video.category),
                tone: AppColorSet.fillPrimary,
              ),
              AppBadge(
                label: l10n.videoCategoryLabel('hot'),
                tone: AppColorSet.fillPrimaryStrong,
              ),
              AppBadge(
                label: l10n.videoHdTag,
                tone: AppColorSet.fillInfo,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionCard(BuildContext context, AppLocalizations l10n) {
    final video = widget.video;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _actionItem(
            context,
            icon: Icons.favorite_rounded,
            label: video.likeLabel,
            color: context.appColor(AppColorSet.danger),
          ),
          _actionItem(
            context,
            icon: Icons.toll_rounded,
            label: video.coinLabel,
            color: context.appColor(AppColorSet.gold),
          ),
          _actionItem(
            context,
            icon: Icons.star_border_rounded,
            label: video.favoriteLabel,
            color: context.appColor(AppColorSet.iconSecondary),
          ),
          _actionItem(
            context,
            icon: Icons.share_outlined,
            label: l10n.videoActionShare,
            color: context.appColor(AppColorSet.iconSecondary),
          ),
        ],
      ),
    );
  }

  Widget _actionItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: AppSpacing.xl),
        SizedBox(height: AppSpacing.xs / 2),
        Text(
          label,
          style: context
              .appTypography(AppFontSet.caption)
              .textStyle
              .copyWith(color: context.appColor(AppColorSet.textSecondary)),
        ),
      ],
    );
  }

  Widget _related(BuildContext context, AppLocalizations l10n) {
    final items = widget.related
        .where((item) => item.id != widget.video.id)
        .take(4)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.videoRelatedTitle,
          style: context
              .appTypography(AppFontSet.titleSmall)
              .textStyle
              .copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: AppSpacing.xs),
        for (final item in items)
          _RelatedVideoTile(
            video: item,
            onTap: () => Navigator.of(context).pushReplacementNamed(
              AppRoutes.videoPlayer,
              arguments: VideoPlayerRouteArgs(
                video: item,
                related: widget.related,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openFullScreen() async {
    if (!mounted) return;
    _fullScreenOpened = true;
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    if (!mounted) {
      await _restoreScreenSettings();
      _fullScreenOpened = false;
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _FullScreenVideoRoute(
          controller: _controller!,
          title: widget.video.title,
        ),
      ),
    );
    await _restoreScreenSettings();
    _fullScreenOpened = false;
  }

  Future<void> _restoreScreenSettings() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  Widget _player(BuildContext context) {
    if (_loading) {
      return Center(
        child: CircularProgressIndicator(
          color: context.appColor(AppColorSet.fillPrimary),
        ),
      );
    }
    if (_error != null || _controller == null) {
      return Center(
        child: Text(
          _error ?? '',
          style: context
              .appTypography(AppFontSet.bodySmall)
              .textStyle
              .copyWith(color: context.appColor(AppColorSet.danger)),
        ),
      );
    }
    return VideoPlayer(_controller!);
  }
}

class _FullScreenVideoRoute extends StatelessWidget {
  const _FullScreenVideoRoute({required this.controller, required this.title});

  final VideoPlayerController controller;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.appColor(AppColorSet.background),
      body: Stack(
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: controller.value.aspectRatio > 0
                  ? controller.value.aspectRatio
                  : 16 / 9,
              child: VideoPlayer(controller),
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.appColor(AppColorSet.overlayScrim),
                    context.appColor(AppColorSet.transparent),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  children: [
                    Tooltip(
                      message: l10n.videoExitFullscreen,
                      child: IconButton(
                        icon: const Icon(Icons.fullscreen_exit_rounded),
                        color: context.appColor(AppColorSet.iconOnPrimary),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.body)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textOnPrimary,
                              ),
                            ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _VideoControls(
              controller: controller,
              isFullscreen: true,
              onToggleFullscreen: () async => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoControls extends StatefulWidget {
  const _VideoControls({
    required this.controller,
    required this.isFullscreen,
    this.onToggleFullscreen,
  });

  final VideoPlayerController? controller;
  final bool isFullscreen;
  final Future<void> Function()? onToggleFullscreen;

  @override
  State<_VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends State<_VideoControls> {
  final _session = VideoScrubSession();

  /// 拖动期间返回跟手目标，否则返回控制器缓存位置。
  Duration get _displayPosition {
    final controller = widget.controller;
    if (controller == null) {
      return Duration.zero;
    }
    return _session.displayPosition(controller.value.position);
  }

  void _beginScrub() {
    final controller = widget.controller;
    if (controller == null) {
      return;
    }
    _session.begin(controller.value.position);
    setState(() {});
  }

  void _updateScrubTarget(double dx, double maxWidth) {
    final controller = widget.controller;
    if (controller == null) {
      return;
    }
    final changed = _session.updateTarget(
      dx: dx,
      maxWidth: maxWidth,
      duration: controller.value.duration,
    );
    if (!changed) {
      return;
    }
    setState(() {});
  }

  /// 松手后提交 seek；generation 保证过期的异步提交不会覆盖新一轮手势。
  Future<void> _commitSeek() async {
    final controller = widget.controller;
    if (controller == null) {
      return;
    }
    final generation = _session.generation;
    final target = _session.target;
    final shouldResume = controller.value.isPlaying;

    // seek 期间平台会发出 isPlaying=false，video_player 收到后会停掉内部位置轮询；
    // 先暂停再 seek、最后恢复播放，确保位置和播放状态都落在目标上。
    if (shouldResume) {
      await controller.pause();
    }
    if (!mounted || !_session.isCurrent(generation)) {
      return;
    }

    await controller.seekTo(target);
    if (!mounted || !_session.isCurrent(generation)) {
      return;
    }

    if (shouldResume) {
      await controller.play();
    }
    if (!mounted || !_session.isCurrent(generation)) {
      return;
    }
    _session.finish(generation);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = widget.controller;
    if (controller == null) {
      return const SizedBox.shrink();
    }
    final toggleFullscreen = widget.onToggleFullscreen;
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final iconColor = context.appColor(AppColorSet.iconOnPrimary);
        final duration = value.duration;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                context.appColor(AppColorSet.overlayScrim),
                context.appColor(AppColorSet.transparent),
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            bottom: widget.isFullscreen,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: widget.isFullscreen
                      ? Row(
                          children: [
                            Tooltip(
                              message: value.isPlaying
                                  ? l10n.videoPause
                                  : l10n.videoPlay,
                              child: IconButton(
                                icon: Icon(
                                  value.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                                color: iconColor,
                                onPressed: () => value.isPlaying
                                    ? controller.pause()
                                    : controller.play(),
                              ),
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Text(
                              '${_formatDuration(_displayPosition)} / ${_formatDuration(duration)}',
                              style: context
                                  .appTypography(AppFontSet.bodySmall)
                                  .textStyle
                                  .copyWith(
                                    color: context.appColor(
                                      AppColorSet.textOnPrimary,
                                    ),
                                  ),
                            ),
                            const Spacer(),
                            if (toggleFullscreen != null)
                              Tooltip(
                                message: l10n.videoExitFullscreen,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.fullscreen_exit_rounded,
                                  ),
                                  color: iconColor,
                                  onPressed: toggleFullscreen,
                                ),
                              ),
                          ],
                        )
                      : Row(
                          children: [
                            Text(
                              '${_formatDuration(_displayPosition)} / ${_formatDuration(duration)}',
                              style: context
                                  .appTypography(AppFontSet.bodySmall)
                                  .textStyle
                                  .copyWith(
                                    color: context.appColor(
                                      AppColorSet.textOnPrimary,
                                    ),
                                  ),
                            ),
                            const Spacer(),
                            if (toggleFullscreen != null)
                              InkWell(
                                onTap: () => unawaited(toggleFullscreen()),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.xs,
                                  ),
                                  child: Text(
                                    l10n.videoFullscreen,
                                    style: context
                                        .appTypography(AppFontSet.bodySmall)
                                        .textStyle
                                        .copyWith(
                                          color: context.appColor(
                                            AppColorSet.textOnPrimary,
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      // 点击用 onTapUp：它只在手势竞技场判定为 tap 时触发。
                      // 若用 onTapDown，按下时会先提交一次 seek，随后拖动开始
                      // 又 _beginScrub 覆盖目标，导致松手后跳回旧位置/00:00。
                      onTapUp: (details) {
                        final dx = details.localPosition.dx;
                        if (dx < 0 || dx > constraints.maxWidth) {
                          return;
                        }
                        _beginScrub();
                        _updateScrubTarget(dx, constraints.maxWidth);
                        unawaited(_commitSeek());
                      },
                      onHorizontalDragStart: (_) {
                        _beginScrub();
                      },
                      onHorizontalDragUpdate: (details) {
                        _updateScrubTarget(
                          details.localPosition.dx,
                          constraints.maxWidth,
                        );
                      },
                      onHorizontalDragEnd: (_) {
                        unawaited(_commitSeek());
                      },
                      child: LinearProgressIndicator(
                        value: duration == Duration.zero
                            ? 0.0
                            : _displayPosition.inMicroseconds /
                                  duration.inMicroseconds,
                        color: context.appColor(AppColorSet.fillPrimary),
                        backgroundColor: context.appColor(
                          AppColorSet.glassBorder,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RelatedVideoTile extends StatelessWidget {
  const _RelatedVideoTile({
    required this.video,
    required this.onTap,
  });

  final VideoItem video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final published = video.createdAt == null
        ? ''
        : ' · ${appShortDate(video.createdAt!, l10n.localeName)}';
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.xs),
                  child: SizedBox(
                    width: AppSpacing.xxl * 3,
                    height: AppSpacing.xxl * 2,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _cover(context, video.coverUrl),
                        Positioned(
                          right: AppSpacing.xs / 2,
                          bottom: AppSpacing.xs / 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs / 2,
                            ),
                            color: context.appColor(AppColorSet.overlayScrim),
                            child: Text(
                              video.playLabel,
                              style: context
                                  .appTypography(AppFontSet.overline)
                                  .textStyle
                                  .copyWith(
                                    color: context.appColor(
                                      AppColorSet.textOnPrimary,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.body)
                            .textStyle
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        '${video.author}$published',
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textSecondary,
                              ),
                            ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      AppBadge(
                        label: l10n.videoCategoryLabel(video.category),
                        tone: AppColorSet.fillPrimaryStrong,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: context.appColor(AppColorSet.divider)),
      ],
    );
  }

  Widget _cover(BuildContext context, String? coverUrl) {
    if (coverUrl == null || coverUrl.isEmpty) {
      return Container(color: context.appColor(AppColorSet.iconPrimary));
    }
    final url = coverUrl.startsWith('http')
        ? coverUrl
        : '${AppConfig.baseUrl}$coverUrl';
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          Container(color: context.appColor(AppColorSet.iconPrimary)),
    );
  }
}

/// 一次 scrub 会话的状态。generation 用于区分不同手势，
/// 让已发出的异步 seek 回调无法覆盖新一轮手势。
class VideoScrubSession {
  Duration _target = Duration.zero;
  bool _active = false;
  int _generation = 0;

  int get generation => _generation;
  bool get isActive => _active;
  Duration get target => _target;

  Duration displayPosition(Duration controllerPosition) =>
      _active ? _target : controllerPosition;

  /// 开始一次新 scrub，返回本次会话的 generation。
  int begin(Duration controllerPosition) {
    _target = controllerPosition;
    _active = true;
    _generation++;
    return _generation;
  }

  /// 更新目标；越界或非活跃会话返回 false（忽略该帧）。
  bool updateTarget({
    required double dx,
    required double maxWidth,
    required Duration duration,
  }) {
    if (!_active) {
      return false;
    }
    final next = resolveVideoScrubTarget(
      dx: dx,
      maxWidth: maxWidth,
      duration: duration,
    );
    if (next == null) {
      return false;
    }
    _target = next;
    return true;
  }

  /// 该 generation 是否仍是当前会话（用于过滤过期的异步提交）。
  bool isCurrent(int generation) => generation == _generation;

  /// 仅当前会话可以结束；过期提交不得清除新一轮的拖动态。
  void finish(int generation) {
    if (!isCurrent(generation)) {
      return;
    }
    _active = false;
  }
}

/// 将进度条本地横坐标换算为拖动目标；越界返回 null 表示忽略该帧。
Duration? resolveVideoScrubTarget({
  required double dx,
  required double maxWidth,
  required Duration duration,
}) {
  if (dx < 0 || dx > maxWidth) {
    return null;
  }
  return duration * (dx / maxWidth);
}

String _formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
}
