import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 纯展示组件：奖品金币与彩带。
class WelfareCoin extends StatelessWidget {
  const WelfareCoin({
    super.key,
    required this.number,
    required this.size,
    required this.showConfetti,
    this.gold = false,
  });

  final String number;
  final double size;
  final bool showConfetti;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (gold) return _buildGold(context);
    final boxSize = showConfetti ? size * _Constants.confettiBoxScale : size;
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showConfetti) ..._buildConfetti(size),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.35, -0.35),
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF0F0F0),
                  Color(0xFFC8C8C8),
                  Color(0xFF9E9E9E),
                ],
                stops: [0.0, 0.35, 0.75, 1.0],
              ),
              boxShadow: [
                const BoxShadow(
                  color: Colors.black26,
                  blurRadius: 14,
                  offset: Offset(2, 8),
                ),
                const BoxShadow(
                  color: Colors.white,
                  blurRadius: 3,
                  offset: Offset(-2, -2),
                ),
              ],
              border: Border.all(color: const Color(0xFFD8D8D8), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF8A8A8A),
                    shadows: const [
                      Shadow(color: Colors.white, offset: Offset(0, 1)),
                    ],
                  ),
                ),
                Text(
                  l10n.welfareCoinCaption,
                  style: TextStyle(
                    fontSize: size * 0.075,
                    color: const Color(0xFFAAAAAA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGold(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            context.appColor(AppColorSet.surface),
            context.appColor(AppColorSet.gold),
            context.appColor(AppColorSet.warning),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: context
              .appColor(AppColorSet.textOnPrimary)
              .withValues(alpha: _Constants.goldBorderAlpha),
          width: _Constants.goldBorderWidth,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Text(
        number,
        maxLines: 1,
        style: TextStyle(
          fontSize: size * _Constants.goldNumberScale,
          fontWeight: FontWeight.w800,
          height: 1,
          color: context.appColor(AppColorSet.fillPrimaryStrong),
        ),
      ),
    );
  }

  List<Widget> _buildConfetti(double coinSize) {
    final colors = [
      Colors.red,
      Colors.amber,
      Colors.blue,
      Colors.green,
      Colors.pink,
      Colors.orange,
      Colors.teal,
      Colors.purple,
    ];
    final radius = coinSize * 0.95;
    return List.generate(colors.length, (i) {
      final angle = (i / colors.length) * 2 * pi;
      return Positioned(
        left: (radius * cos(angle)).abs() * (cos(angle) < 0 ? -1 : 1),
        top: (radius * sin(angle) * 0.8).abs() * (sin(angle) < 0 ? -1 : 1),
        child: Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: colors[i],
            shape: i.isEven ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: i.isEven ? null : BorderRadius.circular(2),
          ),
        ),
      );
    });
  }
}

abstract class _Constants {
  static const double confettiBoxScale = 2;
  static const double goldBorderAlpha = 0.4;
  static const double goldBorderWidth = 1.5;
  static const double goldNumberScale = 0.46;
}
