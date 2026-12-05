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
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: data.color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              data.medal,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
