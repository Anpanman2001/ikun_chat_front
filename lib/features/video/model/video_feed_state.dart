import 'video_item.dart';

class VideoFeedState {
  const VideoFeedState({
    this.category = 'recommend',
    this.query = '',
    this.videos = const [],
    this.loading = false,
    this.errorMessage,
  });

  final String category;
  final String query;
  final List<VideoItem> videos;
  final bool loading;
  final String? errorMessage;

  VideoFeedState copyWith({
    String? category,
    String? query,
    List<VideoItem>? videos,
    bool? loading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VideoFeedState(
      category: category ?? this.category,
      query: query ?? this.query,
      videos: videos ?? this.videos,
      loading: loading ?? this.loading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
