import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

/// 奖品预览展示数据，由 Controller 生成。
class WelfarePrizePreviewData {
  const WelfarePrizePreviewData({required this.amounts});

  final List<String> amounts;
}

/// 纯展示组件：横向奖品预览列表。
class WelfarePrizePreview extends StatelessWidget {
  const WelfarePrizePreview({super.key, required this.data});

  final WelfarePrizePreviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: data.amounts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => Container(
          width: 112,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.welfareSubsidyLabel,
                style: const TextStyle(
                  fontSize: _Constants.labelFontSize,
                  color: Colors.grey,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    l10n.welfarePrizeAmount(data.amounts[i]),
                    style: const TextStyle(
                      fontSize: _Constants.amountFontSize,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF14E1F),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.bolt, size: 16, color: Color(0xFFF14E1F)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const double labelFontSize = 12;
  static const double amountFontSize = 17;
}
