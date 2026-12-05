import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../models/game_score.dart';
import '../../../uikit/widgets/error_state.dart';
import '../../chat/service/chat_service.dart';

/// 排行榜弹窗，数据加载与展示集中在此组件内。
class LeaderboardDialog extends StatefulWidget {
  const LeaderboardDialog({super.key});

  @override
  State<LeaderboardDialog> createState() => _LeaderboardDialogState();
}

class _LeaderboardDialogState extends State<LeaderboardDialog> {
  List<GameScore>? _list;
  Map<String, dynamic>? _myRank;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ChatService.getLeaderboard(),
        ChatService.getMyRank(),
      ]);
      _list = results[0] as List<GameScore>;
      _myRank = results[1] as Map<String, dynamic>;
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return FDialog(
      title: const Text('排行榜'),
      body: SizedBox(
        width: double.maxFinite,
        child: _loading
            ? const Center(child: FCircularProgress())
            : _error != null
            ? ErrorState(
                message: _error!,
                useGhostButton: true,
                onRetry: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _load();
                },
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_list != null) ..._list!.map(_buildRow),
                  if (_list == null || _list!.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('暂无数据', style: TextStyle(color: Colors.grey)),
                    ),
                  if (_myRank != null) ...[
                    const Divider(height: 24),
                    Text(
                      '我的排名：第${_myRank!['rank']}名  分数 ${_myRank!['score']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ],
              ),
      ),
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => Navigator.of(context).pop(),
          child: const Text('关闭'),
        ),
      ],
    );
  }

  Widget _buildRow(GameScore item) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: item.isFirst
            ? Colors.amber.shade100
            : item.isSecond
            ? Colors.grey.shade200
            : item.isThird
            ? Colors.brown.shade100
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              item.medalEmoji,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(item.nickname)),
          Text(
            '${item.score}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
