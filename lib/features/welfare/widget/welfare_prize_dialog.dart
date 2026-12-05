import 'package:flutter/material.dart';

import 'welfare_coin.dart';

/// 中奖弹窗展示数据，由 Controller 生成。
class WelfarePrizeDialogData {
  const WelfarePrizeDialogData({
    required this.coin,
    required this.prize,
    required this.streak,
  });

  final String coin;
  final String prize;
  final int streak;
}

/// 纯展示组件：中奖弹窗。
class WelfarePrizeDialog extends StatelessWidget {
  const WelfarePrizeDialog({super.key, required this.data});

  final WelfarePrizeDialogData data;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Colors.grey,
                  ),
                ),
              ),
              WelfareCoin(number: data.coin, size: 90, showConfetti: true),
              const SizedBox(height: 20),
              const Text(
                '恭喜你获得',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 6),
              Text(
                data.prize,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text.rich(
                TextSpan(
                  text: '积分可在惊喜商城兑换各类精品 ',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                  children: [
                    TextSpan(
                      text: '查看奖品',
                      style: TextStyle(
                        color: Color(0xFFF14E1F),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Text(
                '再连续抽奖 ${7 - data.streak} 天，得1次额外抽奖机会！',
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    '分享喜悦',
                    style: TextStyle(color: Colors.black87),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
