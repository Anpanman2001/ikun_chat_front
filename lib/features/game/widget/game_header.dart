import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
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
    final l10n = AppLocalizations.of(context);
    final urgent = data.timeLeft <= _Constants.urgentTimeSeconds;
    final textStyle = context
        .appTypography(AppFontSet.title)
        .textStyle
        .copyWith(fontWeight: FontWeight.w600);
    final timeColor = urgent
        ? context.appColor(AppColorSet.danger)
        : context.appColor(AppColorSet.textPrimary);
    final radius = context.appShape(AppShapeSet.radiusSm);

    return Column(
      children: [
        Row(
          children: [
            Text(l10n.gameHeaderScore(data.score), style: textStyle),
            const Spacer(),
            if (data.playing && urgent)
              SizedBox(
                width: AppSpacing.xl + AppSpacing.sm,
                height: AppSpacing.xl + AppSpacing.sm,
                child: LottieHelper.network(
                  LottieHelper.heartBeat,
                  width: AppSpacing.xl + AppSpacing.sm,
                  height: AppSpacing.xl + AppSpacing.sm,
                ),
              ),
            Text(
              l10n.gameHeaderTime(data.timeLeft),
              style: textStyle.copyWith(color: timeColor),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: SizedBox(
            height: _Constants.progressHeight,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: context.appColor(AppColorSet.fillNeutral),
                    borderRadius: BorderRadius.circular(radius),
                  ),
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (data.timeLeft / data.totalTime).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: urgent
                          ? context.appColor(AppColorSet.danger)
                          : context.appColor(AppColorSet.fillPrimary),
                      borderRadius: BorderRadius.circular(radius),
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

abstract class _Constants {
  static const int urgentTimeSeconds = 10;
  static const double progressHeight = 6;
}
