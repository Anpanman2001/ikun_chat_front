import 'package:flutter/foundation.dart';

import '../../../core/localization/app_l10n.dart';
import '../model/video_feed_state.dart';
import '../model/video_item.dart';
import '../service/video_repository.dart';

class VideoFeedController extends ChangeNotifier {
  VideoFeedController({VideoRepository? repository})
    : _repository = repository ?? VideoRepository() {
    loadFeed();
  }

  final VideoRepository _repository;
  VideoFeedState _state = const VideoFeedState();
  int _generation = 0;
  bool _disposed = false;

  VideoFeedState get state => _state;

  List<VideoItem> get visibleVideos {
    final query = _state.query.trim().toLowerCase();
    if (query.isEmpty) return _state.videos;
    return _state.videos.where((video) {
      return video.title.toLowerCase().contains(query) ||
          video.author.toLowerCase().contains(query) ||
          video.category.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> loadFeed() async {
    final generation = ++_generation;
    _state = _state.copyWith(loading: true, clearError: true);
    notifyListeners();
    try {
      final videos = await _repository.fetchFeed(_state.category);
      if (_disposed || generation != _generation) return;
      _state = _state.copyWith(videos: videos, loading: false);
      notifyListeners();
    } catch (_) {
      if (_disposed || generation != _generation) return;
      _state = _state.copyWith(
        videos: const [],
        loading: false,
        errorMessage: AppL10n.require.videoLoadFailed,
      );
      notifyListeners();
    }
  }

  Future<void> setCategory(String category) async {
    if (category == _state.category) return;
    _state = _state.copyWith(category: category);
    notifyListeners();
    await loadFeed();
  }

  void setSearch(String query) {
    if (query == _state.query) return;
    _state = _state.copyWith(query: query);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
