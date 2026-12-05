import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';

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
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: onReset,
          child: const Icon(
            Icons.restart_alt,
            size: _Constants.resetIconSize,
            color: Colors.grey,
          ),
        ),
        GestureDetector(
          onTap: onRecords,
          child: Text(
            l10n.welfareRecordsTitle,
            style: const TextStyle(
              fontSize: _Constants.recordsFontSize,
              color: Colors.black87,
            ),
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
    final l10n = AppLocalizations.of(context);
    final brand = context.appColor(AppColorSet.fillPrimary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _Constants.logoVerticalGap),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: _Constants.logoFontSize,
            fontWeight: FontWeight.w900,
            color: _Constants.logoColor,
            letterSpacing: _Constants.logoLetterSpacing,
          ),
          children: [
            TextSpan(text: l10n.welfareLogoPrefix),
            TextSpan(
              text: l10n.welfareLogoAccent,
              style: TextStyle(
                color: brand,
                fontSize: _Constants.logoAccentFontSize,
                shadows: [
                  Shadow(
                    color: _Constants.logoShadowColor,
                    offset: Offset(1, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            TextSpan(text: l10n.welfareLogoSuffix),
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
    final l10n = AppLocalizations.of(context);
    final brand = context.appColor(AppColorSet.fillPrimary);
    return Container(
      padding: const EdgeInsets.all(_Constants.cardPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_Constants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: _Constants.shadowAlpha),
            blurRadius: _Constants.shadowBlur,
            offset: const Offset(0, _Constants.shadowOffsetY),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: _Constants.thumbnailSize,
            height: _Constants.thumbnailSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_Constants.thumbnailRadius),
              gradient: const LinearGradient(
                colors: [_Constants.gradientStart, _Constants.gradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Icon(
                Icons.celebration,
                size: _Constants.thumbnailIconSize,
                color: brand,
              ),
            ),
          ),
          const SizedBox(width: _Constants.fieldGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: _Constants.titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: _Constants.smallGap),
                Text(
                  l10n.welfareTaskPointsHint,
                  style: const TextStyle(
                    fontSize: _Constants.hintFontSize,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  l10n.welfareTaskDeadline,
                  style: const TextStyle(
                    fontSize: _Constants.deadlineFontSize,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: _Constants.smallGap),
          ElevatedButton(
            onPressed: onClaim,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_Constants.buttonRadius),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: _Constants.buttonHorizontalPadding,
                vertical: _Constants.buttonVerticalPadding,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.welfareClaimTask,
              style: const TextStyle(fontSize: _Constants.hintFontSize),
            ),
          ),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const double resetIconSize = 20;
  static const double recordsFontSize = 15;
  static const double logoVerticalGap = 18;
  static const double logoFontSize = 46;
  static const double logoAccentFontSize = 50;
  static const double logoLetterSpacing = 2;
  static const Color logoColor = Color(0xFF4A4A4A);
  static const Color logoShadowColor = Color(0xFFB83300);
  static const double cardPadding = 12;
  static const double cardRadius = 14;
  static const double shadowAlpha = 0.06;
  static const double shadowBlur = 8;
  static const double shadowOffsetY = 3;
  static const double thumbnailSize = 62;
  static const double thumbnailRadius = 10;
  static const double thumbnailIconSize = 30;
  static const Color gradientStart = Color(0xFFFFD9C0);
  static const Color gradientEnd = Color(0xFFFFB98A);
  static const double fieldGap = 12;
  static const double smallGap = 4;
  static const double titleFontSize = 14;
  static const double hintFontSize = 12;
  static const double deadlineFontSize = 11;
  static const double buttonRadius = 18;
  static const double buttonHorizontalPadding = 14;
  static const double buttonVerticalPadding = 8;
}
