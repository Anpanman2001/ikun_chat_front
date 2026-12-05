import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_color_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 统一的错误/空态视图，替代各页面重复的错误 Column。
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon,
    this.useGhostButton = false,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData? icon;
  final bool useGhostButton;

  @override
  Widget build(BuildContext context) {
    final muted = context.appColor(AppColorSet.textSecondary);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon ?? FIcons.cloudOff,
            size: _Constants.errorIconSize,
            color: muted,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            message,
            style: TextStyle(color: muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          FButton(
            variant: useGhostButton
                ? FButtonVariant.ghost
                : FButtonVariant.primary,
            onPress: onRetry,
            prefix: const Icon(FIcons.refreshCw),
            child: Text(AppLocalizations.of(context).commonRetry),
          ),
        ],
      ),
    );
  }
}

abstract class _Constants {
  static const double errorIconSize = 64;
}
