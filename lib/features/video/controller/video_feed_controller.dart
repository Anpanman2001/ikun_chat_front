import 'package:flutter/foundation.dart';

import '../../../core/localization/app_l10n.dart';
import '../model/video_feed_state.dart';
import '../service/video_repository.dart';

class VideoFeedController extends ChangeNotifier {
  VideoFeedController({VideoRepository? repository})
    : _repository = repository ?? VideoRepository() {
    loadFeed();
  }

  final VideoRepository _repository;
  VideoFeedState _state = const VideoFeedState();
  bool _disposed = false;

  VideoFeedState get state => _state;

  Future<void> loadFeed() async {
    _state = _state.copyWith(loading: true, clearError: true);
    notifyListeners();
    try {
      final videos = await _repository.fetchFeed(_state.category);
      if (_disposed) return;
      _state = _state.copyWith(videos: videos, loading: false);
      notifyListeners();
    } catch (_) {
      if (_disposed) return;
      _state = _state.copyWith(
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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
