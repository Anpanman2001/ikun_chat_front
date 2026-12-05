import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_Constants.dialogRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _Constants.horizontalPadding,
          _Constants.topPadding,
          _Constants.horizontalPadding,
          _Constants.bottomPadding,
        ),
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
                    size: _Constants.closeIconSize,
                    color: Colors.grey,
                  ),
                ),
              ),
              WelfareCoin(
                number: data.coin,
                size: _Constants.coinSize,
                showConfetti: true,
              ),
              const SizedBox(height: _Constants.sectionGap),
              Text(
                l10n.welfarePrizeWonTitle,
                style: const TextStyle(
                  fontSize: _Constants.subtitleFontSize,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: _Constants.smallGap),
              Text(
                data.prize,
                style: const TextStyle(
                  fontSize: _Constants.prizeFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: _Constants.fieldGap),
              Text.rich(
                TextSpan(
                  text: '${l10n.welfarePointsHint} ',
                  style: const TextStyle(
                    fontSize: _Constants.hintFontSize,
                    color: Colors.grey,
                  ),
                  children: [
                    TextSpan(
                      text: l10n.welfareViewPrizes,
                      style: const TextStyle(
                        color: _Constants.accentColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: _Constants.fieldGapLarge),
              Text(
                l10n.welfareStreakHint(
                  _Constants.streakTarget - data.streak,
                ),
                style: const TextStyle(
                  fontSize: _Constants.hintFontSize,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: _Constants.sectionGap),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        _Constants.buttonRadius,
                      ),
                    ),
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(
                      vertical: _Constants.buttonVerticalPadding,
                    ),
                  ),
                  child: Text(
                    l10n.welfareShareJoy,
                    style: const TextStyle(color: Colors.black87),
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

abstract class _Constants {
  static const double dialogRadius = 20;
  static const double horizontalPadding = 24;
  static const double topPadding = 28;
  static const double bottomPadding = 24;
  static const double closeIconSize = 20;
  static const double coinSize = 90;
  static const double sectionGap = 20;
  static const double subtitleFontSize = 14;
  static const double smallGap = 6;
  static const double prizeFontSize = 20;
  static const double fieldGap = 10;
  static const double fieldGapLarge = 14;
  static const double hintFontSize = 13;
  static const Color accentColor = Color(0xFFF14E1F);
  static const int streakTarget = 7;
  static const double buttonRadius = 28;
  static const double buttonVerticalPadding = 14;
}
