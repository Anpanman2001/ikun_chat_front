import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/config/app_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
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
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final video = await _repository.fetchPlayInfo(widget.video.id);
      final url = video.videoUrl.startsWith('http')
          ? video.videoUrl
          : '${AppConfig.baseUrl}${video.videoUrl}';
      final controller = VideoPlayerController.networkUrl(Uri.parse(url));
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _loading = false;
      });
      await controller.play();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.videoPlayerTitle),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 16 / 9, child: _player(context)),
              SizedBox(height: AppSpacing.lg),
              Text(
                widget.video.title,
                style: context
                    .appTypography(AppFontSet.title)
                    .textStyle
                    .copyWith(fontWeight: FontWeight.w700),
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
            ],
          ),
        ),
      ),
    );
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
          VideoPlayer(_controller!),
          VideoProgressIndicator(_controller!, allowScrubbing: true),
        ],
      ),
    );
  }
}
