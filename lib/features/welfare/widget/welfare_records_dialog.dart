import 'package:flutter/material.dart';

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
                const Text(
                  '抽奖记录',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (records.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(
                  child: Text(
                    '暂无记录，快去刮一张吧',
                    style: TextStyle(color: Colors.grey),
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
