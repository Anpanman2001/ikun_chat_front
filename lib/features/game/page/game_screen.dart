import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../utils/lottie_helper.dart';
import '../controller/game_controller.dart';
import '../model/game_state.dart';
import '../widget/game_cell.dart';
import '../widget/game_header.dart';
import '../widget/leaderboard_dialog.dart';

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
    final l10n = AppLocalizations.of(context);
    final score = controller.state.score;
    final bestScore = controller.state.bestScore;

    showFDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx, style, animation) => FDialog(
        title: Text(l10n.gameOverTitle),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: _Constants.trophyHeight,
              child: LottieHelper.network(
                LottieHelper.trophy,
                placeholder: Icon(
                  FIcons.trophy,
                  size: _Constants.trophyIconSize,
                  color: _Constants.trophyColor,
                ),
              ),
            ),
            const SizedBox(height: _Constants.smallGap),
            Text(
              l10n.gameScoreCurrent(score),
              style: const TextStyle(
                fontSize: _Constants.scoreFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: _Constants.smallGap),
            Text(
              l10n.gameScoreBest(bestScore),
              style: TextStyle(
                color: FTheme.of(context).colors.mutedForeground,
              ),
            ),
          ],
        ),
        actions: [
          FButton(
            variant: FButtonVariant.ghost,
            onPress: controller.submitScore,
            child: Text(l10n.gameSubmitScore),
          ),
          FButton(
            variant: FButtonVariant.ghost,
            onPress: _showLeaderboard,
            child: Text(l10n.gameViewLeaderboard),
          ),
          FButton(
            onPress: () {
              Navigator.of(ctx).pop();
              controller.startGame();
            },
            child: Text(l10n.gamePlayAgain),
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
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<GameController>();
    final state = controller.state;
    _syncState(state);

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.gameTitle),
        titleAlignment: Alignment.center,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_Constants.pagePadding),
          child: Stack(
            children: [
              Column(
                children: [
                  GameHeader(data: controller.headerData),
                  const SizedBox(height: _Constants.sectionGap),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: _Constants.gridColumns,
                      mainAxisSpacing: _Constants.gridSpacing,
                      crossAxisSpacing: _Constants.gridSpacing,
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
                      l10n.gameBestScore(state.bestScore),
                      style: TextStyle(
                        color: FTheme.of(context).colors.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: _Constants.fieldGap),
                    SizedBox(
                      width: double.infinity,
                      child: FButton(
                        onPress: controller.startGame,
                        size: FButtonSizeVariant.lg,
                        prefix: const Icon(FIcons.play),
                        child: Text(
                          l10n.gameStart,
                          style: const TextStyle(
                            fontSize: _Constants.startFontSize,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: _Constants.fieldGapLarge),
                  ],
                ],
              ),
              if (state.popupScore > 0)
                Positioned(
                  top: MediaQuery.of(context).size.height * _Constants.popupTopRatio,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: _Constants.popupScaleBegin, end: 1),
                      duration: const Duration(
                        milliseconds: _Constants.popupAnimMs,
                      ),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Text(
                        l10n.gameScorePopup(state.popupScore),
                        style: const TextStyle(
                          fontSize: _Constants.popupFontSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ),
                ),
              if (state.comboDisplay >= _Constants.comboVisibleThreshold)
                Positioned(
                  top: MediaQuery.of(context).size.height * _Constants.comboTopRatio,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      l10n.gameCombo(state.comboDisplay),
                      style: TextStyle(
                        fontSize: _Constants.comboFontSize,
                        fontWeight: FontWeight.bold,
                        color: state.comboDisplay >= _Constants.comboPurpleThreshold
                            ? Colors.purple
                            : state.comboDisplay >= _Constants.comboRedThreshold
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

abstract class _Constants {
  static const double pagePadding = 16;
  static const double sectionGap = 24;
  static const int gridColumns = 3;
  static const double gridSpacing = 16;
  static const double fieldGap = 12;
  static const double fieldGapLarge = 16;
  static const double trophyHeight = 100;
  static const double trophyIconSize = 64;
  static const Color trophyColor = Color(0xFFFFC107);
  static const double smallGap = 8;
  static const double scoreFontSize = 20;
  static const double startFontSize = 18;
  static const double popupTopRatio = 0.25;
  static const double comboTopRatio = 0.65;
  static const double popupScaleBegin = 1.4;
  static const int popupAnimMs = 500;
  static const double popupFontSize = 36;
  static const double comboFontSize = 24;
  static const int comboVisibleThreshold = 3;
  static const int comboPurpleThreshold = 10;
  static const int comboRedThreshold = 5;
}
