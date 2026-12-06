import '../../../core/network/api_client.dart';
import '../model/video_item.dart';

/// 视频接口：Feed 与播放信息。
class VideoRepository {
  VideoRepository({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<List<VideoItem>> fetchFeed(String category) async {
    final result = await _api.get<List<VideoItem>>(
      '/api/videos/feed?category=$category',
      fromJson: (json) => (json as List)
          .map((e) => VideoItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
    return result.when(
      success: (data) => data,
      failure: (statusCode, message) => throw Exception(message),
    );
  }

  Future<VideoItem> fetchPlayInfo(int id) async {
    final result = await _api.get<VideoItem>(
      '/api/videos/$id/play',
      fromJson: (json) => VideoItem.fromJson(json as Map<String, dynamic>),
    );
    return result.when(
      success: (data) => data,
      failure: (statusCode, message) => throw Exception(message),
    );
  }
}
