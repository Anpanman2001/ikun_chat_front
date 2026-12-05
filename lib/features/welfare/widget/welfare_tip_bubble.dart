import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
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
            l10n.welfareStreakHint(
              _Constants.streakTarget - data.streak,
            ),
            style: const TextStyle(
              fontSize: _Constants.hintFontSize,
              color: _Constants.accentColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            data.hasScratchedToday
                ? l10n.welfareTodayUsed
                : l10n.welfareTodayAvailable,
            style: const TextStyle(
              fontSize: _Constants.subHintFontSize,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const int streakTarget = 7;
  static const double hintFontSize = 14;
  static const double subHintFontSize = 13;
  static const Color accentColor = Color(0xFFE85D2A);
}
