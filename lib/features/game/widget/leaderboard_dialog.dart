import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../uikit/widgets/error_state.dart';
import '../controller/leaderboard_controller.dart';
import '../model/leaderboard_state.dart';
import 'leaderboard_row.dart';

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

/// 排行榜视图：只读 State / ViewModel 并分发重试事件。
class LeaderboardView extends StatelessWidget {
  const LeaderboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LeaderboardController>();
    final state = controller.state;

    return FDialog(
      title: const Text('排行榜'),
      body: SizedBox(
        width: double.maxFinite,
        child: state.loading
            ? const Center(child: FCircularProgress())
            : state.errorMessage != null
            ? ErrorState(
                message: state.errorMessage!,
                useGhostButton: true,
                onRetry: controller.load,
              )
            : _buildContent(controller, state),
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

  Widget _buildContent(LeaderboardController controller, LeaderboardState state) {
    final myRank = controller.myRankText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...controller.rows.map((row) => LeaderboardRow(data: row)),
        if (state.empty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('暂无数据', style: TextStyle(color: Colors.grey)),
          ),
        if (myRank != null) ...[
          const Divider(height: 24),
          Text(
            myRank,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ],
    );
  }
}
