import 'package:flutter/material.dart';

import '../../../models/game_score.dart';

/// 排行榜单行的展示数据，由 Controller 生成。
class LeaderboardRowData {
  const LeaderboardRowData({
    required this.nickname,
    required this.score,
    required this.medal,
    required this.color,
  });

  final String nickname;
  final int score;
  final String medal;
  final Color? color;
}

/// 纯展示组件：排行榜单行。
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({super.key, required this.data});

  final LeaderboardRowData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: _Constants.rowGap),
      padding: const EdgeInsets.symmetric(
        horizontal: _Constants.horizontalPadding,
        vertical: _Constants.verticalPadding,
      ),
      decoration: BoxDecoration(
        color: data.color,
        borderRadius: BorderRadius.circular(_Constants.rowRadius),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _Constants.medalWidth,
            child: Text(
              data.medal,
              style: const TextStyle(
                fontSize: _Constants.medalFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: Text(data.nickname)),
          Text(
            '${data.score}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

/// GameScore 到展示数据的映射，放在 view 层避免 model 依赖颜色常量。
extension LeaderboardRowMapper on GameScore {
  LeaderboardRowData toRowData() => LeaderboardRowData(
    nickname: nickname,
    score: score,
    medal: medalEmoji,
    color: isFirst
        ? Colors.amber.shade100
        : isSecond
        ? Colors.grey.shade200
        : isThird
        ? Colors.brown.shade100
        : null,
  );
}

abstract class _Constants {
  static const double rowGap = 3;
  static const double horizontalPadding = 12;
  static const double verticalPadding = 6;
  static const double rowRadius = 8;
  static const double medalWidth = 36;
  static const double medalFontSize = 16;
}
