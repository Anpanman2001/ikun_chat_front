import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:chatfront/core/localization/app_l10n.dart';
import 'package:chatfront/core/network/api_client.dart';
import 'package:chatfront/core/network/auth_state.dart';
import 'package:chatfront/features/auth/controller/login_controller.dart';
import 'package:chatfront/features/auth/controller/register_controller.dart';
import 'package:chatfront/features/auth/service/auth_repository.dart';
import 'package:chatfront/features/chat/model/chat_insight.dart';
import 'package:chatfront/features/chat/model/chat_state.dart';
import 'package:chatfront/features/video/controller/video_feed_controller.dart';
import 'package:chatfront/features/video/model/video_item.dart';
import 'package:chatfront/features/video/service/video_repository.dart';
import 'package:chatfront/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class CountingAuthRepository extends AuthRepository {
  final Completer<AuthResult> _completer = Completer<AuthResult>();
  int calls = 0;

  @override
  Future<AuthResult> login({
    required String username,
    required String password,
  }) {
    calls++;
    return _completer.future;
  }

  @override
  Future<AuthResult> register({
    required String username,
    required String password,
  }) {
    calls++;
    return _completer.future;
  }

  void complete() => _completer.complete(AuthResult.success());
}

class FakeVideoRepository extends VideoRepository {
  final List<Completer<List<VideoItem>>> requests = [];

  @override
  Future<List<VideoItem>> fetchFeed(String category) {
    final completer = Completer<List<VideoItem>>();
    requests.add(completer);
    return completer.future;
  }
}

class CountingAdapter implements HttpClientAdapter {
  CountingAdapter(this.statusCode);

  final int statusCode;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString(
      '{"error":"boom"}',
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

VideoItem _video(String title) => VideoItem(
  id: 1,
  title: title,
  category: 'recommend',
  coverUrl: null,
  videoUrl: '',
  author: 'author',
  authorAvatar: null,
  durationSeconds: 10,
  playCount: 0,
  danmakuCount: 0,
  createdAt: null,
);

void main() {
  setUp(() {
    AppL10n.setCurrent(lookupAppLocalizations(const Locale('zh')));
  });

  test('AI 摘要可显式清除', () {
    final state = ChatState(
      aiSummary: const AiSummary(summary: 'old', messageCount: 1),
    );
    expect(state.copyWith().aiSummary, isNotNull);
    expect(state.copyWith(clearAiSummary: true).aiSummary, isNull);
  });

  test('登录按钮重复提交只发一次请求', () async {
    final repository = CountingAuthRepository();
    final controller = LoginController(repository: repository);
    final first = controller.login(username: 'tester', password: '123456');
    final second = controller.login(username: 'tester', password: '123456');

    expect(repository.calls, 1);
    repository.complete();
    await Future.wait([first, second]);
    controller.dispose();
  });

  test('注册按钮重复提交只发一次请求', () async {
    final repository = CountingAuthRepository();
    final controller = RegisterController(repository: repository);
    final first = controller.register(
      username: 'tester',
      password: '123456',
      confirmPassword: '123456',
    );
    final second = controller.register(
      username: 'tester',
      password: '123456',
      confirmPassword: '123456',
    );

    expect(repository.calls, 1);
    repository.complete();
    await Future.wait([first, second]);
    controller.dispose();
  });

  test('旧分类的慢响应不会覆盖新分类结果', () async {
    final repository = FakeVideoRepository();
    final controller = VideoFeedController(repository: repository);
    final first = controller.loadFeed();
    await Future<void>.delayed(Duration.zero);
    final second = controller.setCategory('hot');
    await Future<void>.delayed(Duration.zero);

    repository.requests[2].complete([_video('new')]);
    await second;
    repository.requests[1].complete([_video('old')]);
    await first;

    expect(controller.state.videos.single.title, 'new');
    controller.dispose();
  });

  test('视频搜索按标题过滤', () async {
    final repository = FakeVideoRepository();
    final controller = VideoFeedController(repository: repository);
    final loading = controller.loadFeed();
    await Future<void>.delayed(Duration.zero);
    repository.requests.last.complete([_video('ikun'), _video('car')]);
    await loading;

    controller.setSearch('car');
    expect(controller.visibleVideos.single.title, 'car');
    controller.dispose();
  });

  test('POST 失败不重试，GET 失败按配置重试', () async {
    final adapter = CountingAdapter(HttpStatus.internalServerError);
    final dio = Dio()..httpClientAdapter = adapter;
    final api = ApiClient(dio: dio, authState: AuthState(), maxRetries: 1);

    final post = await api.post<int>('/test', fromJson: (_) => 1);
    final get = await api.get<int>('/test', fromJson: (_) => 1);

    expect(post.isSuccess, isFalse);
    expect(get.isSuccess, isFalse);
    expect(adapter.calls, 3);
  });
}
