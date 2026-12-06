import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 单条抽奖记录的展示数据，由 Controller 生成。
class WelfareRecordData {
  const WelfareRecordData({
    required this.icon,
    required this.prize,
    required this.date,
    required this.time,
  });

  final String icon;
  final String prize;
  final String date;
  final String time;
}

/// 纯展示组件：抽奖记录弹窗。
class WelfareRecordsDialog extends StatelessWidget {
  const WelfareRecordsDialog({super.key, required this.records});

  final List<WelfareRecordData> records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.welfareRecordsTitle,
                  style: const TextStyle(
                    fontSize: _Constants.titleFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(
                    Icons.close,
                    size: 20,
                    color: context.appColor(AppColorSet.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (records.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: _Constants.emptyPadding,
                ),
                child: Center(
                  child: Text(
                    l10n.welfareNoRecords,
                    style: context
                        .appTypography(AppFontSet.bodySmall)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textSecondary),
                        ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 320,
                child: ListView.separated(
                  itemCount: records.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final record = records[i];
                    return ListTile(
                      dense: true,
                      leading: Text(
                        record.icon,
                        style: const TextStyle(fontSize: 22),
                      ),
                      title: Text(record.prize),
                      subtitle: Text('${record.date} ${record.time}'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const double titleFontSize = 18;
  static const double emptyPadding = 30;
}
