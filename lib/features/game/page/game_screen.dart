import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../controller/game_controller.dart';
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

/// 游戏页视图：只负责渲染与弹窗，游戏规则由 Controller 处理。
class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  @override
  void initState() {
    super.initState();
    final controller = context.read<GameController>();
    controller.onNotice = _notice;
    controller.onError = _error;
    controller.onGameOver = _showGameOverDialog;
  }

  void _notice(String message) {
    if (!mounted) return;
    showFToast(context: context, title: Text(message));
  }

  void _error(String message) {
    if (!mounted) return;
    showFToast(
      context: context,
      variant: FToastVariant.destructive,
      title: Text(message),
    );
  }

  void _showGameOverDialog() {
    if (!mounted) return;
    final theme = FTheme.of(context);
    final controller = context.read<GameController>();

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
              '本次得分：${controller.score}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '历史最高：${controller.bestScore}',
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
    final theme = FTheme.of(context);
    final controller = context.watch<GameController>();
    final totalTime = GameController.totalTime;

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
                  Row(
                    children: [
                      Text(
                        '分数: ${controller.score}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (controller.playing && controller.timeLeft <= 10)
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: LottieHelper.network(
                            LottieHelper.heartBeat,
                            width: 36,
                            height: 36,
                          ),
                        ),
                      Text(
                        '时间: ${controller.timeLeft}s',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: controller.timeLeft <= 10
                              ? theme.colors.destructive
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 6,
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: theme.colors.muted,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: controller.timeLeft / totalTime,
                            child: Container(
                              decoration: BoxDecoration(
                                color: controller.timeLeft > 10
                                    ? theme.colors.primary
                                    : theme.colors.destructive,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: List.generate(GameController.holeCount, (i) {
                        return GestureDetector(
                          onTap: () => controller.whack(i),
                          child: _buildCell(i, controller.moleStates[i]),
                        );
                      }),
                    ),
                  ),
                  if (!controller.playing) ...[
                    Text(
                      '最高分: ${controller.bestScore}',
                      style: TextStyle(color: theme.colors.mutedForeground),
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
              if (controller.popupScore > 0)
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
                        '+${controller.popupScore}',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ),
              if (controller.comboDisplay >= 3)
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.65,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      'Combo x${controller.comboDisplay}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: controller.comboDisplay >= 10
                            ? Colors.purple
                            : controller.comboDisplay >= 5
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

  Widget _buildCell(int index, int state) {
    if (state == 0) return _buildHole();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: _buildMole(state, key: ValueKey('mole_${index}_$state')),
    );
  }

  Widget _buildHole() {
    final theme = FTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colors.muted,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildMole(int state, {Key? key}) {
    final size = _moleSize(state);
    final opacity = _moleOpacity(state);
    final angle = _moleAngle(state);
    final widget = Container(
      key: key,
      decoration: BoxDecoration(
        color: state == 3 ? Colors.orange[300] : Colors.brown[400],
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Center(
        child: state == 3
            ? const Text('💥', style: TextStyle(fontSize: 32))
            : const Text('🐹', style: TextStyle(fontSize: 32)),
      ),
    );

    return Transform.scale(
      scale: size,
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(angle: angle, child: widget),
      ),
    );
  }

  double _moleSize(int state) {
    switch (state) {
      case 1:
        return 1.15;
      case 2:
        return 1.0;
      case 3:
        return 0.7;
      case 4:
        return 0.2;
      default:
        return 1.0;
    }
  }

  double _moleOpacity(int state) => state == 4 ? 0.2 : 1.0;

  double _moleAngle(int state) => state == 3 ? 0.3 : 0;
}
