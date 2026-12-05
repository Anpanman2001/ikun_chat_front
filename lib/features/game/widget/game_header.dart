import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../utils/lottie_helper.dart';

/// 游戏顶部状态区展示数据，由 Controller 生成。
class GameHeaderData {
  const GameHeaderData({
    required this.score,
    required this.timeLeft,
    required this.totalTime,
    required this.playing,
  });

  final int score;
  final int timeLeft;
  final int totalTime;
  final bool playing;
}

/// 纯展示组件：分数、倒计时与进度条。
class GameHeader extends StatelessWidget {
  const GameHeader({super.key, required this.data});

  final GameHeaderData data;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final urgent = data.timeLeft <= 10;

    return Column(
      children: [
        Row(
          children: [
            Text(
              '分数: ${data.score}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (data.playing && urgent)
              SizedBox(
                width: 36,
                height: 36,
                child: LottieHelper.network(
                  LottieHelper.heartBeat,
                  width: 36,
                  height: 36,
                ),
              ),
            Text(
              '时间: ${data.timeLeft}s',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: urgent ? theme.colors.destructive : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: theme.colors.muted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: data.timeLeft / data.totalTime,
                  child: Container(
                    decoration: BoxDecoration(
                      color: urgent
                          ? theme.colors.destructive
                          : theme.colors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
