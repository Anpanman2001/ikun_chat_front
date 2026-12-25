import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_header.dart';
import '../../../utils/lottie_helper.dart';
import '../../shell/controller/shell_controller.dart';
import '../controller/game_controller.dart';
import '../model/game_state.dart';
import '../service/game_repository.dart';
import '../widget/game_cell.dart';
import '../widget/game_header.dart';
import '../widget/leaderboard_dialog.dart';

/// 游戏页入口：默认展示双模式选择中心，选中打地鼠后注入对应 Controller。
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _whackMode = false;

  @override
  Widget build(BuildContext context) {
    final active = context.select<ShellController, bool>(
      (controller) => controller.state.currentIndex == 1,
    );
    if (_whackMode) {
      return ChangeNotifierProvider(
        create: (_) => GameController(),
        child: GameView(
          active: active,
          onBack: () => setState(() => _whackMode = false),
        ),
      );
    }
    return GameHubView(
      onStartWhack: () => setState(() => _whackMode = true),
      onStartMath: () => Navigator.of(context).pushNamed(AppRoutes.mathDuel),
      onShowLeaderboard: _showLeaderboard,
    );
  }

  void _showLeaderboard() {
    if (!mounted) return;
    showFDialog<void>(
      context: context,
      builder: (ctx, style, animation) => const LeaderboardDialog(),
    );
  }
}

/// 游戏模式选择中心（P2-1）。
class GameHubView extends StatelessWidget {
  const GameHubView({
    super.key,
    required this.onStartWhack,
    required this.onStartMath,
    required this.onShowLeaderboard,
  });

  final VoidCallback onStartWhack;
  final VoidCallback onStartMath;
  final VoidCallback onShowLeaderboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return FutureBuilder<int>(
      future: GameRepository().loadBestTimeMs(),
      builder: (context, snapshot) {
        final bestMs = snapshot.data ?? 0;
        final fastest = bestMs > 0
            ? '${(bestMs / 1000).toStringAsFixed(1)}s'
            : '--';
        return _buildHub(context, l10n, fastest);
      },
    );
  }

  Widget _buildHub(
    BuildContext context,
    AppLocalizations l10n,
    String fastest,
  ) {
    return FScaffold(
      header: AppHeader(
        title: Text(l10n.gameCenterTitle),
        titleAlignment: Alignment.center,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.gameCenterSubtitle,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(color: context.appColor(AppColorSet.textSecondary)),
              ),
              SizedBox(height: AppSpacing.md),
              _MathModeCard(
                onStart: onStartMath,
                fastest: fastest,
              ),
              SizedBox(height: AppSpacing.md),
              _WhackModeCard(onStart: onStartWhack),
              SizedBox(height: AppSpacing.md),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                onTap: onShowLeaderboard,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.appColor(AppColorSet.fillPrimarySubtle),
                        borderRadius: BorderRadius.circular(
                          context.appShape(AppShapeSet.radiusMd),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        FIcons.trophy,
                        color: context.appColor(AppColorSet.fillPrimary),
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.gameLeaderboardEntry,
                            style: context
                                .appTypography(AppFontSet.label)
                                .textStyle
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.gameLeaderboardEntrySub(fastest),
                            style: context
                                .appTypography(AppFontSet.bodySmall)
                                .textStyle
                                .copyWith(
                                  color: context.appColor(
                                    AppColorSet.textSecondary,
                                  ),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: context.appColor(AppColorSet.textTertiary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MathModeCard extends StatelessWidget {
  const _MathModeCard({required this.onStart, required this.fastest});

  final VoidCallback onStart;
  final String fastest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: context.appColor(AppColorSet.fillPrimarySubtle),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusMd),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '÷×',
                  style: context
                      .appTypography(AppFontSet.titleLarge)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.fillPrimary),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.gameModeMathTitle,
                          style: context
                              .appTypography(AppFontSet.titleSmall)
                              .textStyle
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.appColor(AppColorSet.fillPrimary),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            l10n.gameModeMathBadge,
                            style: context
                                .appTypography(AppFontSet.caption)
                                .textStyle
                                .copyWith(
                                  color: context.appColor(
                                    AppColorSet.textOnPrimary,
                                  ),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.gameModeMathDesc,
                      style: context
                          .appTypography(AppFontSet.bodySmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textSecondary),
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Divider(height: 1, color: context.appColor(AppColorSet.divider)),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  '⚡ ${l10n.gameModeAiRace}',
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(color: context.appColor(AppColorSet.info)),
                ),
              ),
              Expanded(
                child: Text(
                  '🏆 ${l10n.gameModeAsyncPk}',
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(color: context.appColor(AppColorSet.warning)),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mathMyTime(fastest),
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                ),
              ),
              AppButton(
                label: l10n.gameStartDuel,
                onPressed: onStart,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WhackModeCard extends StatelessWidget {
  const _WhackModeCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.fillWarningSubtle),
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusMd),
              ),
            ),
            alignment: Alignment.center,
            child: const Text('🐹', style: TextStyle(fontSize: 24)),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.gameModeWhackTitle,
                  style: context
                      .appTypography(AppFontSet.titleSmall)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.gameModeWhackDesc,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
              ],
            ),
          ),
          AppButton(
            variant: AppButtonVariant.secondary,
            label: l10n.gameStartWhack,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

/// 打地鼠视图：只读 State / ViewModel，负责渲染与弹窗。
class GameView extends StatefulWidget {
  const GameView({super.key, required this.active, this.onBack});

  final bool active;
  final VoidCallback? onBack;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<GameController>().setActive(widget.active);
  }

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

    showFDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx, style, animation) => FDialog(
        title: Text(l10n.gameOverTitle),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: AppSpacing.xxl * 3,
              child: LottieHelper.network(
                LottieHelper.trophy,
                placeholder: Icon(
                  FIcons.trophy,
                  size: AppSpacing.xxl * 2,
                  color: context.appColor(AppColorSet.gold),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              l10n.gameScoreCurrent(score),
              style: context
                  .appTypography(AppFontSet.title)
                  .textStyle
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              l10n.gameScoreBest(bestScore),
              style: context
                  .appTypography(AppFontSet.bodySmall)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textSecondary)),
            ),
          ],
        ),
        actions: [
          AppButton(
            variant: AppButtonVariant.ghost,
            label: l10n.gameSubmitScore,
            onPressed: controller.submitScore,
          ),
          AppButton(
            variant: AppButtonVariant.ghost,
            label: l10n.gameViewLeaderboard,
            onPressed: _showLeaderboard,
          ),
          AppButton(
            label: l10n.gamePlayAgain,
            onPressed: () {
              Navigator.of(ctx).pop();
              controller.startGame();
            },
          ),
        ],
      ),
    );
  }

  void _showLeaderboard() {
    if (!mounted) return;
    showFDialog<void>(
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

    final comboColor = state.comboDisplay >= _Constants.comboPurpleThreshold
        ? context.appColor(AppColorSet.fillPrimaryStrong)
        : state.comboDisplay >= _Constants.comboRedThreshold
        ? context.appColor(AppColorSet.warning)
        : context.appColor(AppColorSet.fillPrimary);

    return FScaffold(
      header: AppHeader(
        title: Text(l10n.gameModeWhackTitle),
        titleAlignment: Alignment.center,
        leading: widget.onBack == null
            ? const []
            : [FHeaderAction.back(onPress: widget.onBack)],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Stack(
            children: [
              Column(
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: GameHeader(data: controller.headerData),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: _Constants.gridColumns,
                      mainAxisSpacing: AppSpacing.lg,
                      crossAxisSpacing: AppSpacing.lg,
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
                      style: context
                          .appTypography(AppFontSet.bodySmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textSecondary),
                          ),
                    ),
                    SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: l10n.gameStart,
                      icon: FIcons.play,
                      onPressed: controller.startGame,
                      expanded: true,
                    ),
                    SizedBox(height: AppSpacing.lg),
                  ],
                ],
              ),
              if (state.popupScore > 0)
                Positioned(
                  top:
                      MediaQuery.of(context).size.height *
                      _Constants.popupTopRatio,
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
                        style: context
                            .appTypography(AppFontSet.display)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.fillPrimary),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),
                ),
              if (state.comboDisplay >= _Constants.comboVisibleThreshold)
                Positioned(
                  top:
                      MediaQuery.of(context).size.height *
                      _Constants.comboTopRatio,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      l10n.gameCombo(state.comboDisplay),
                      style: context
                          .appTypography(AppFontSet.titleLarge)
                          .textStyle
                          .copyWith(
                            color: comboColor,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(
                                color: context.appColor(AppColorSet.shadow),
                                blurRadius: AppSpacing.sm,
                              ),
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
  static const int gridColumns = 3;
  static const double popupTopRatio = 0.25;
  static const double comboTopRatio = 0.65;
  static const double popupScaleBegin = 1.4;
  static const int popupAnimMs = 500;
  static const int comboVisibleThreshold = 3;
  static const int comboPurpleThreshold = 10;
  static const int comboRedThreshold = 5;
}
