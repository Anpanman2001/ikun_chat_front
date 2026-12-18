import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../core/utils/app_logger.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../uikit/widgets/app_status_dot.dart';
import '../model/video_item.dart';
import '../service/video_repository.dart';

/// 视频播放页参数。
class VideoPlayerRouteArgs {
  const VideoPlayerRouteArgs({required this.video});

  final VideoItem video;
}

/// 视频播放页。
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.video});

  final VideoItem video;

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
    return FScaffold(
      childPad: false,
      header: AppHeader(
        title: Text(l10n.videoPlayerTitle),
        leading: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 16 / 9, child: _player(context)),
              SizedBox(height: AppSpacing.md),
              Text(
                widget.video.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appTypography(AppFontSet.title).textStyle,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                widget.video.author,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.textSecondary),
                    ),
              ),
              SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppBadge(
                    label: l10n.videoCategoryLabel(widget.video.category),
                    tone: AppColorSet.fillPrimary,
                  ),
                  AppBadge(
                    label: widget.video.durationLabel,
                    icon: AppIcons.clock,
                    tone: AppColorSet.fillInfo,
                  ),
                  AppBadge(
                    label: l10n.videoPlayCount(widget.video.playLabel),
                    icon: AppIcons.video,
                  ),
                  AppBadge(
                    label: l10n.videoDanmakuCount(widget.video.danmakuLabel),
                    icon: AppIcons.message,
                  ),
                  AppStatusDot(
                    tone: AppStatusTone.info,
                    size: AppSpacing.sm,
                    label: l10n.videoPlayableStatus,
                  ),
                  if (widget.video.createdAt != null)
                    Text(
                      l10n.videoPublishedAt(
                        appShortDate(widget.video.createdAt!, l10n.localeName),
                      ),
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textTertiary),
                          ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusMd),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(child: VideoPlayer(_controller!)),
          _VideoControls(
            controller: _controller!,
            isFullscreen: false,
            onToggleFullscreen: _openFullScreen,
          ),
        ],
      ),
    );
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

  final VideoPlayerController controller;
  final bool isFullscreen;
  final Future<void> Function()? onToggleFullscreen;

  @override
  State<_VideoControls> createState() => _VideoControlsState();
}

class _VideoControlsState extends State<_VideoControls> {
  final _session = VideoScrubSession();

  /// 拖动期间返回跟手目标，否则返回控制器缓存位置。
  Duration get _displayPosition =>
      _session.displayPosition(widget.controller.value.position);

  void _beginScrub() {
    _session.begin(widget.controller.value.position);
    setState(() {});
  }

  void _updateScrubTarget(double dx, double maxWidth) {
    final changed = _session.updateTarget(
      dx: dx,
      maxWidth: maxWidth,
      duration: widget.controller.value.duration,
    );
    if (!changed) {
      return;
    }
    setState(() {});
  }

  /// 松手后提交 seek；generation 保证过期的异步提交不会覆盖新一轮手势。
  Future<void> _commitSeek() async {
    final controller = widget.controller;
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
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  child: Row(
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
                          message: widget.isFullscreen
                              ? l10n.videoExitFullscreen
                              : l10n.videoFullscreen,
                          child: IconButton(
                            icon: Icon(
                              widget.isFullscreen
                                  ? Icons.fullscreen_exit_rounded
                                  : Icons.fullscreen_rounded,
                            ),
                            color: iconColor,
                            onPressed: toggleFullscreen,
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
