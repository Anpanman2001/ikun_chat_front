import 'package:flutter/material.dart';

/// 福利页提示气泡展示数据，由 Controller 生成。
class WelfareTipBubbleData {
  const WelfareTipBubbleData({
    required this.streak,
    required this.hasScratchedToday,
  });

  final int streak;
  final bool hasScratchedToday;
}

/// 纯展示组件：连续抽奖提示与今日机会。
class WelfareTipBubble extends StatelessWidget {
  const WelfareTipBubble({super.key, required this.data});

  final WelfareTipBubbleData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '再连续抽奖 ${7 - data.streak} 天，得1次额外抽奖机会！',
            style: const TextStyle(fontSize: 14, color: Color(0xFFE85D2A)),
          ),
          const SizedBox(height: 3),
          Text(
            data.hasScratchedToday ? '今日机会已用完' : '今日可刮：1张普通通卡',
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
