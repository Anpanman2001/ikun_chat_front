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
}
