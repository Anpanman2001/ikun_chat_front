import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../controller/game_controller.dart';
import '../model/game_state.dart';
import '../widget/game_cell.dart';
import '../widget/game_header.dart';
import '../widget/leaderboard_dialog.dart';
import '../../../utils/lottie_helper.dart';

/// 游戏页入口：注入 Controller。
class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: const GameView(),
    );
  }
}

/// 游戏页视图：只读 State / ViewModel，负责渲染与弹窗。
class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  void _syncState(GameState state) {
    if (!state.gameOver && state.notice == null && state.actionError == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<GameController>();
      final current = controller.state;

      if (current.gameOver) {
        controller.clearGameOver();
        _showGameOverDialog(controller);
      }
      if (current.notice != null) {
        showFToast(context: context, title: Text(current.notice!));
        controller.clearNotice();
      }
      if (current.actionError != null) {
        showFToast(
          context: context,
          variant: FToastVariant.destructive,
          title: Text(current.actionError!),
        );
        controller.clearActionError();
      }
    });
  }

  void _showGameOverDialog(GameController controller) {
    final theme = FTheme.of(context);
    final score = controller.state.score;
    final bestScore = controller.state.bestScore;

    showFDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx, style, animation) => FDialog(
        title: const Text('游戏结束！'),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 100,
              child: LottieHelper.network(
                LottieHelper.trophy,
                placeholder: Icon(
                  FIcons.trophy,
                  size: 64,
                  color: const Color(0xFFFFC107),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '本次得分：$score',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '历史最高：$bestScore',
              style: TextStyle(color: theme.colors.mutedForeground),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: controller.submitScore,
            child: const Text('提交分数'),
          ),
          FButton(
            variant: FButtonVariant.ghost,
            onPress: _showLeaderboard,
            child: const Text('查看排行榜'),
          ),
          FButton(
            onPress: () {
              Navigator.of(ctx).pop();
              controller.startGame();
            },
            child: const Text('再来一局'),
          ),
        ],
      ),
    );
  }

  void _showLeaderboard() {
    if (!mounted) return;
    showFDialog(
      context: context,
      builder: (ctx, style, animation) => const LeaderboardDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final state = controller.state;
    _syncState(state);

    return FScaffold(
      header: FHeader.nested(
        title: const Text('打地鼠'),
        titleAlignment: Alignment.center,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Stack(
            children: [
              Column(
                children: [
                  GameHeader(data: controller.headerData),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: controller.cells
                          .map(
                            (cell) => GameCell(
                              data: cell,
                              onTap: () => controller.whack(cell.index),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  if (!state.playing) ...[
                    Text(
                      '最高分: ${state.bestScore}',
                      style: TextStyle(
                        color: FTheme.of(context).colors.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FButton(
                        onPress: controller.startGame,
                        size: FButtonSizeVariant.lg,
                        prefix: const Icon(FIcons.play),
                        child: const Text(
                          '开始游戏',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
              if (state.popupScore > 0)
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.25,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 1.4, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Text(
                        '+${state.popupScore}',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ),
              if (state.comboDisplay >= 3)
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.65,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Combo x${state.comboDisplay}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: state.comboDisplay >= 10
                            ? Colors.purple
                            : state.comboDisplay >= 5
                            ? Colors.red
                            : Colors.orange,
                        shadows: const [
                          Shadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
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
