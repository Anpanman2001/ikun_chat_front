import 'package:chatfront/features/video/page/video_player_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const duration = Duration(seconds: 100);

  test('条内点击按本地坐标换算目标位置', () {
    expect(
      resolveVideoScrubTarget(dx: 25, maxWidth: 100, duration: duration),
      duration * 0.25,
    );
    expect(
      resolveVideoScrubTarget(dx: 50, maxWidth: 100, duration: duration),
      duration * 0.5,
    );
    expect(
      resolveVideoScrubTarget(dx: 100, maxWidth: 100, duration: duration),
      duration,
    );
  });

  test('越界更新被忽略，保留最后一个条内目标', () {
    expect(
      resolveVideoScrubTarget(dx: -1, maxWidth: 100, duration: duration),
      isNull,
    );
    expect(
      resolveVideoScrubTarget(dx: 100.01, maxWidth: 100, duration: duration),
      isNull,
    );
  });

  test('按下即拖动：拖动目标不被按下瞬间的旧 seek 覆盖', () {
    final session = VideoScrubSession();
    const startedAt = Duration(seconds: 10);

    final tapGeneration = session.begin(startedAt);
    session.updateTarget(dx: 20, maxWidth: 100, duration: duration);
    expect(session.target, duration * 0.2);

    // 拖动开始后再 begin 一次（旧实现会在此把 target 重置为 controller.position）。
    final dragGeneration = session.begin(startedAt);
    session.updateTarget(dx: 70, maxWidth: 100, duration: duration);
    expect(session.target, duration * 0.7);

    // 旧手势的异步提交到达时，已被新 generation 判定为过期：
    // 它既不能结束会话，也不能改掉新目标。
    session.finish(tapGeneration);
    expect(session.isActive, isTrue);
    expect(session.target, duration * 0.7);
    expect(session.isCurrent(tapGeneration), isFalse);
    expect(session.isCurrent(dragGeneration), isTrue);

    session.finish(dragGeneration);
    expect(session.isActive, isFalse);
    expect(session.displayPosition(Duration(seconds: 3)), Duration(seconds: 3));
  });

  test('非活跃会话忽略坐标更新', () {
    final session = VideoScrubSession();
    expect(
      session.updateTarget(dx: 50, maxWidth: 100, duration: duration),
      isFalse,
    );
    expect(session.target, Duration.zero);
  });
}
