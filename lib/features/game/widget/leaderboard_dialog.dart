import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../models/game_score.dart';
import '../../../uikit/widgets/error_state.dart';
import '../controller/leaderboard_controller.dart';

/// 排行榜弹窗入口：注入 Controller。
class LeaderboardDialog extends StatelessWidget {
  const LeaderboardDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LeaderboardController(),
      child: const LeaderboardView(),
    );
  }
}

/// 排行榜视图：只负责渲染与重试事件转发。
class LeaderboardView extends StatelessWidget {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LeaderboardController>();

    return FDialog(
      title: const Text('排行榜'),
      body: SizedBox(
        width: double.maxFinite,
        child: controller.loading
            ? const Center(child: FCircularProgress())
            : controller.error != null
            ? ErrorState(
                message: controller.error!,
                useGhostButton: true,
                onRetry: controller.load,
              )
            : _buildContent(controller),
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

  Widget _buildContent(LeaderboardController controller) {
    final list = controller.list;
    final myRank = controller.myRank;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (list != null) ...list.map(_buildRow),
        if (list == null || list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('暂无数据', style: TextStyle(color: Colors.grey)),
          ),
        if (myRank != null) ...[
          const Divider(height: 24),
          Text(
            '我的排名：第${myRank['rank']}名  分数 ${myRank['score']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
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
