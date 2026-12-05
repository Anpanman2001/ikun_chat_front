import 'package:flutter/material.dart';

import '../../../uikit/theme/app_colors.dart';

/// 福利页顶栏：重置入口与抽奖记录入口。
class WelfareTopBar extends StatelessWidget {
  const WelfareTopBar({
    super.key,
    required this.onReset,
    required this.onRecords,
  });

  final VoidCallback onReset;
  final VoidCallback onRecords;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onReset,
          child: const Icon(Icons.restart_alt, size: 20, color: Colors.grey),
        ),
        GestureDetector(
          onTap: onRecords,
          child: const Text(
            '抽奖记录',
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

/// 福利页品牌标题。
class WelfareLogo extends StatelessWidget {
  const WelfareLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 46,
            fontWeight: FontWeight.w900,
            color: Color(0xFF4A4A4A),
            letterSpacing: 2,
          ),
          children: const [
            TextSpan(text: '每日'),
            TextSpan(
              text: '乐',
              style: TextStyle(
                color: AppColors.brand,
                fontSize: 50,
                shadows: [
                  Shadow(
                    color: Color(0xFFB83300),
                    offset: Offset(1, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            TextSpan(text: '到'),
          ],
        ),
      ),
    );
  }
}

/// 任务卡片。
class WelfareTaskCard extends StatelessWidget {
  const WelfareTaskCard({super.key, required this.title, this.onClaim});

  final String title;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD9C0), Color(0xFFFFB98A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(Icons.celebration, size: 30, color: AppColors.brand),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '得积分，规则详情 ›',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Text(
                  '需2026/12/04 00:00前完成',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onClaim,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('领取任务', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
