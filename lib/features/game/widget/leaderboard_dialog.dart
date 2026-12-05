import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<LeaderboardController>();
    final state = controller.state;

    return FDialog(
      title: Text(l10n.leaderboardTitle),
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
            : _buildContent(controller, state, l10n),
      ),
      actions: [
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }

  Widget _buildContent(
    LeaderboardController controller,
    LeaderboardState state,
    AppLocalizations l10n,
  ) {
    final myRank = controller.myRankText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...controller.rows.map((row) => LeaderboardRow(data: row)),
        if (state.empty)
          Padding(
            padding: const EdgeInsets.all(_Constants.emptyPadding),
            child: Text(
              l10n.commonNoData,
              style: const TextStyle(color: Colors.grey),
            ),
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

abstract class _Constants {
  static const double emptyPadding = 24;
}
