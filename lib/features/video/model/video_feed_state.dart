import 'video_item.dart';

class VideoFeedState {
  const VideoFeedState({
    this.category = 'recommend',
    this.videos = const [],
    this.loading = false,
    this.errorMessage,
  });

  final String category;
  final List<VideoItem> videos;
  final bool loading;
  final String? errorMessage;

  VideoFeedState copyWith({
    String? category,
    List<VideoItem>? videos,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VideoFeedState(
      category: category ?? this.category,
      videos: videos ?? this.videos,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
