import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../uikit/theme/app_color_set.dart';
import '../../../../uikit/theme/app_font_set.dart';
import '../../../../uikit/theme/app_shape_set.dart';
import '../../../../uikit/theme/app_spacing.dart';
import '../../../../uikit/theme/app_theme_scope.dart';
import '../../../../uikit/widgets/app_button.dart';
import '../../../../uikit/widgets/app_card.dart';
import '../../../../uikit/widgets/app_header.dart';
import '../../service/leaderboard_repository.dart';
import '../controller/math_duel_controller.dart';
import '../model/math_duel_state.dart';
import '../model/math_question.dart';
import '../widget/gesture_pad.dart';

/// 算术对决页面：注入 Controller。
class MathDuelScreen extends StatelessWidget {
  const MathDuelScreen({super.key, required this.args});

  final MathDuelRouteArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final controller = MathDuelController();
        controller.start(
          mode: args.isAsyncPk ? MathDuelMode.asyncPk : MathDuelMode.aiRace,
          targetTimeMs: args.targetTimeMs,
          targetNickname: args.targetNickname,
        );
        return controller;
      },
      child: MathDuelView(args: args),
    );
  }
}

/// 算术对决视图：只读 State / ViewModel，负责渲染与弹窗。
class MathDuelView extends StatefulWidget {
  const MathDuelView({super.key, required this.args});

  final MathDuelRouteArgs args;

  @override
  State<MathDuelView> createState() => _MathDuelViewState();
}

class _MathDuelViewState extends State<MathDuelView> {
  bool _resultShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.args.isAsyncPk) _showPkConfirm();
    });
  }

  void _syncState(MathDuelState state) {
    if (state.notice == null && state.actionError == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<MathDuelController>();
      if (controller.state.notice != null) {
        showFToast(context: context, title: Text(controller.state.notice!));
        controller.clearNotice();
      }
      if (controller.state.actionError != null) {
        showFToast(
          context: context,
          variant: FToastVariant.destructive,
          title: Text(controller.state.actionError!),
        );
        controller.clearActionError();
      }
    });
  }

  void _showPkConfirm() {
    final l10n = AppLocalizations.of(context);
    final seconds = (widget.args.targetTimeMs / 1000).toStringAsFixed(1);
    showFDialog<void>(
      context: context,
      builder: (ctx, style, animation) => FDialog(
        title: Text(l10n.mathPkHeader),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.mathPkGoal(seconds),
              style: context
                  .appTypography(AppFontSet.titleSmall)
                  .textStyle
                  .copyWith(
                    color: context.appColor(AppColorSet.fillPrimary),
                    fontWeight: FontWeight.w700,
                  ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              l10n.mathPkGoalSub,
              style: context.appTypography(AppFontSet.bodySmall).textStyle,
            ),
            SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            SizedBox(height: AppSpacing.md),
            Text(
              l10n.mathRulesTitle,
              style: context
                  .appTypography(AppFontSet.body)
                  .textStyle
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.sm),
            ...[
              l10n.mathRule1,
              l10n.mathRule2,
              l10n.mathRule3,
              l10n.mathRule4,
              l10n.mathRule5,
            ].map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  line,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          AppButton(
            label: l10n.mathStartChallenge,
            onPressed: () => Navigator.of(ctx).pop(),
            expanded: true,
          ),
        ],
      ),
    );
  }

  void _showResult() {
    final controller = context.read<MathDuelController>();
    final state = controller.state;
    final l10n = AppLocalizations.of(context);
    final completed = state.correctCount >= MathDuelState.totalCorrectRequired;
    final mySeconds = (state.resultTimeMs / 1000).toStringAsFixed(1);
    final total = state.questionNumber;
    final rate = total > 0
        ? (state.correctCount / total * 100).round().clamp(0, 100)
        : 0;

    final subtitle = !completed
        ? state.mode == MathDuelMode.aiRace
            ? l10n.mathIncompleteAi
            : l10n.mathIncompleteTarget
        : switch (state.mode) {
            MathDuelMode.aiRace => state.won
                ? l10n.mathWinSubAi(
                    ((state.aiTimeMs - state.resultTimeMs) / 1000)
                        .abs()
                        .toStringAsFixed(1),
                  )
                : l10n.mathLoseSubAi(
                    ((state.resultTimeMs - state.aiTimeMs) / 1000)
                        .abs()
                        .toStringAsFixed(1),
                  ),
            MathDuelMode.asyncPk => state.won
                ? l10n.mathWinSubAsync(
                    (state.targetTimeMs / 1000).toStringAsFixed(1),
                  )
                : l10n.mathLoseSubAsync(
                    ((state.resultTimeMs - state.targetTimeMs) / 1000)
                        .abs()
                        .toStringAsFixed(1),
                  ),
          };

    showFDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx, style, animation) => FDialog(
        title: Text(completed && state.won
            ? l10n.mathWinTitle
            : l10n.mathLoseTitle),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              subtitle,
              style: context
                  .appTypography(AppFontSet.body)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textSecondary)),
            ),
            SizedBox(height: AppSpacing.lg),
            if (completed) ...[
              _ResultCompare(
                mySeconds: mySeconds,
                opponentSeconds: state.mode == MathDuelMode.aiRace
                    ? (state.aiTimeMs / 1000).toStringAsFixed(1)
                    : (state.targetTimeMs / 1000).toStringAsFixed(1),
                opponentLabel: state.mode == MathDuelMode.aiRace
                    ? l10n.mathAiOpponent
                    : l10n.mathLeaderboardTitle,
                accuracy: l10n.mathAccuracy(state.correctCount, rate),
              ),
              SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.appColor(AppColorSet.fillPrimarySubtle),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusCard),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.mathScoreConvert,
                        style: context
                            .appTypography(AppFontSet.bodySmall)
                            .textStyle
                            .copyWith(
                              color: context
                                  .appColor(AppColorSet.textSecondary),
                            ),
                      ),
                    ),
                    Text(
                      l10n.mathScorePoints(state.resultScore),
                      style: context
                          .appTypography(AppFontSet.titleSmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.fillPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ] else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.appColor(AppColorSet.fillNeutral),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusCard),
                  ),
                ),
                child: Center(
                  child: Text(
                    l10n.mathCorrectProgress(
                      state.correctCount,
                      MathDuelState.totalCorrectRequired,
                    ),
                    style: context
                        .appTypography(AppFontSet.titleSmall)
                        .textStyle
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          AppButton(
            variant: AppButtonVariant.ghost,
            label: l10n.mathViewLeaderboard,
            onPressed: () {
              Navigator.of(ctx).pop();
              _showLeaderboard();
            },
          ),
          AppButton(
            label: l10n.gamePlayAgain,
            onPressed: () {
              Navigator.of(ctx).pop();
              _resultShown = false;
              controller.start(mode: state.mode);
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
      builder: (ctx, style, animation) => _MathLeaderboardDialog(
        onChallenge: (targetTimeMs, targetNickname) {
          Navigator.of(ctx).pop();
          Navigator.of(context).pushNamed(
            AppRoutes.mathDuel,
            arguments: MathDuelRouteArgs(
              targetTimeMs: targetTimeMs,
              targetNickname: targetNickname,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<MathDuelController>();
    final state = controller.state;

    if (state.finished && !_resultShown) {
      _resultShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showResult();
      });
    }
    _syncState(state);

    return FScaffold(
      header: AppHeader(
        title: Text(l10n.gameModeMathTitle),
        leading: [
          FHeaderAction.back(
            onPress: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _QuizBody(
            state: state,
            controller: controller,
            onRecognized: controller.submit,
          ),
        ),
      ),
    );
  }

}

class _QuizBody extends StatelessWidget {
  const _QuizBody({
    required this.state,
    required this.controller,
    required this.onRecognized,
  });

  final MathDuelState state;
  final MathDuelController controller;
  final ValueChanged<MathRelation?> onRecognized;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final question = state.question;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProgressDots(correct: state.correctCount),
        SizedBox(height: AppSpacing.md),
        _RaceBar(state: state),
        SizedBox(height: AppSpacing.md),
        _TimerBar(state: state),
        SizedBox(height: AppSpacing.md),
        if (question != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _FormulaCard(
                  caption: l10n.mathLeftFormula,
                  expression: question.leftExpression,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Text(
                  '?',
                  style: context
                      .appTypography(AppFontSet.titleLarge)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.fillPrimary),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Expanded(
                child: _FormulaCard(
                  caption: l10n.mathRightFormula,
                  expression: question.rightExpression,
                ),
              ),
            ],
          ),
        SizedBox(height: AppSpacing.md),
        _DrawArea(state: state, onRecognized: onRecognized),
        SizedBox(height: AppSpacing.md),
        Text(
          l10n.mathRuleBank,
          textAlign: TextAlign.center,
          style: context
              .appTypography(AppFontSet.bodySmall)
              .textStyle
              .copyWith(color: context.appColor(AppColorSet.textTertiary)),
        ),
      ],
    );
  }
}

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.correct});

  final int correct;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < MathDuelState.totalCorrectRequired; i++)
          Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.only(right: AppSpacing.xs),
              decoration: BoxDecoration(
                color: i < correct
                    ? context.appColor(AppColorSet.fillPrimary)
                    : context.appColor(AppColorSet.fillNeutral),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _RaceBar extends StatelessWidget {
  const _RaceBar({required this.state});

  final MathDuelState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = MathDuelState.totalCorrectRequired;
    final myProgress = state.correctCount / total;
    final opponentProgress = state.mode == MathDuelMode.aiRace
        ? state.aiCorrect / total
        : (state.targetTimeMs > 0
            ? (state.elapsedMs / state.targetTimeMs).clamp(0.0, 1.0)
            : 0.0);
    final opponentLabel = state.mode == MathDuelMode.aiRace
        ? l10n.mathAiOpponent
        : state.targetNickname;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          _ProgressLine(
            label: l10n.mathMe,
            value: myProgress,
            color: context.appColor(AppColorSet.fillPrimary),
            text: l10n.mathCorrectProgress(state.correctCount, total),
          ),
          SizedBox(height: AppSpacing.sm),
          _ProgressLine(
            label: opponentLabel,
            value: opponentProgress,
            color: context.appColor(AppColorSet.fillInfo),
            text: state.mode == MathDuelMode.aiRace
                ? l10n.mathCorrectProgress(state.aiCorrect, total)
                : l10n.mathTimeSeconds(
                    (state.targetTimeMs / 1000).toStringAsFixed(1),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.label,
    required this.value,
    required this.color,
    required this.text,
  });

  final String label;
  final double value;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.fillNeutral),
              borderRadius: BorderRadius.circular(3),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        SizedBox(
          width: 64,
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _TimerBar extends StatelessWidget {
  const _TimerBar({required this.state});

  final MathDuelState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final urgent = state.timeLeft <= 3;
    final color = urgent
        ? context.appColor(AppColorSet.danger)
        : context.appColor(AppColorSet.warning);
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Text(
            l10n.mathTimeLimit,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
          const Spacer(),
          Text(
            l10n.mathSecondsUnit,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textTertiary)),
          ),
          SizedBox(width: AppSpacing.xs),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
            alignment: Alignment.center,
            child: Text(
              '${state.timeLeft}',
              style: context
                  .appTypography(AppFontSet.labelLarge)
                  .textStyle
                  .copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormulaCard extends StatelessWidget {
  const _FormulaCard({required this.caption, required this.expression});

  final String caption;
  final String expression;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Text(
            caption,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textTertiary)),
          ),
          SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              expression,
              maxLines: 1,
              style: context
                  .appTypography(AppFontSet.titleSmall)
                  .textStyle
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawArea extends StatelessWidget {
  const _DrawArea({
    required this.state,
    required this.onRecognized,
  });

  final MathDuelState state;
  final ValueChanged<MathRelation?> onRecognized;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final feedback = state.feedback;
    final color = feedback == null
        ? context.appColor(AppColorSet.fillPrimary)
        : feedback.correct
        ? context.appColor(AppColorSet.success)
        : context.appColor(AppColorSet.danger);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusCard),
        ),
        border: Border.all(color: color, width: 2),
      ),
      child: feedback != null
          ? _FeedbackContent(feedback: feedback)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.mathDrawPrompt,
                  style: context
                      .appTypography(AppFontSet.label)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.mathDrawHint,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textSecondary),
                      ),
                ),
                SizedBox(height: AppSpacing.sm),
                Divider(height: 1, color: context.appColor(AppColorSet.divider)),
                SizedBox(height: AppSpacing.sm),
                GesturePad(
                  enabled: state.playing,
                  height: 140,
                  onRecognized: onRecognized,
                ),
              ],
            ),
    );
  }
}

class _FeedbackContent extends StatelessWidget {
  const _FeedbackContent({required this.feedback});

  final AnswerFeedback feedback;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = feedback.correct
        ? context.appColor(AppColorSet.success)
        : context.appColor(AppColorSet.danger);
    final title = feedback.correct
        ? l10n.mathCorrectBanner
        : feedback.timeout
        ? l10n.mathTimeoutBanner
        : l10n.mathWrongBanner;
    final detail = feedback.timeout
        ? l10n.mathFeedbackTimeout
        : l10n.mathFeedbackWrong(feedback.expected.symbol);

    return SizedBox(
      height: 180,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                feedback.correct ? Icons.check : Icons.close,
                color: context.appColor(AppColorSet.textOnPrimary),
                size: 24,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: context
                  .appTypography(AppFontSet.titleSmall)
                  .textStyle
                  .copyWith(color: color, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.xs),
            Text(
              feedback.correct
                  ? l10n.mathRecognized(feedback.recognized?.symbol ?? '')
                  : detail,
              style: context
                  .appTypography(AppFontSet.bodySmall)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textSecondary)),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              l10n.mathNextQuestion,
              style: context
                  .appTypography(AppFontSet.bodySmall)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textTertiary)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCompare extends StatelessWidget {
  const _ResultCompare({
    required this.mySeconds,
    required this.opponentSeconds,
    required this.opponentLabel,
    required this.accuracy,
  });

  final String mySeconds;
  final String opponentSeconds;
  final String opponentLabel;
  final String accuracy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final my = double.tryParse(mySeconds) ?? 0;
    final op = double.tryParse(opponentSeconds) ?? 0;
    final max = my > op ? my : op;
    if (max <= 0) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mathCompareTitle,
            style: context
                .appTypography(AppFontSet.label)
                .textStyle
                .copyWith(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.mathMe,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.fillPrimary),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Text(
                l10n.mathTimeSeconds(mySeconds),
                style: context
                    .appTypography(AppFontSet.titleSmall)
                    .textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.fillPrimary),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          _Bar(value: my / max, color: context.appColor(AppColorSet.fillPrimary)),
          SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  opponentLabel,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.fillInfo),
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Text(
                l10n.mathTimeSeconds(opponentSeconds),
                style: context
                    .appTypography(AppFontSet.titleSmall)
                    .textStyle
                    .copyWith(
                      color: context.appColor(AppColorSet.fillInfo),
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          _Bar(value: op / max, color: context.appColor(AppColorSet.fillInfo)),
          SizedBox(height: AppSpacing.sm),
          Text(
            accuracy,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textTertiary)),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.fillNeutral),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

/// 算术对决排行榜弹窗，可从榜单直接发起异步 PK。
class _MathLeaderboardDialog extends StatelessWidget {
  const _MathLeaderboardDialog({required this.onChallenge});

  final void Function(int targetTimeMs, String targetNickname) onChallenge;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final controller = MathDuelLeaderboardController();
        controller.load();
        return controller;
      },
      child: _MathLeaderboardView(onChallenge: onChallenge),
    );
  }
}

class _MathLeaderboardView extends StatelessWidget {
  const _MathLeaderboardView({required this.onChallenge});

  final void Function(int targetTimeMs, String targetNickname) onChallenge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<MathDuelLeaderboardController>();
    final state = controller.state;

    return FDialog(
      title: Text(l10n.mathLeaderboardTitle),
      body: SizedBox(
        width: double.maxFinite,
        child: state.loading
            ? const Center(child: FCircularProgress())
            : state.errorMessage != null
            ? Text(
                state.errorMessage!,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(color: context.appColor(AppColorSet.danger)),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.mathLeaderboardSub,
                    style: context
                        .appTypography(AppFontSet.bodySmall)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textSecondary),
                        ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  ...controller.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${e.rank}',
                              style: context
                                  .appTypography(AppFontSet.labelLarge)
                                  .textStyle
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.nickname,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.appTypography(
                                    AppFontSet.body,
                                  ).textStyle,
                                ),
                                Text(
                                  l10n.mathTimeSeconds(
                                    (e.timeMs / 1000).toStringAsFixed(1),
                                  ),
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
                          FButton(
                            variant: FButtonVariant.secondary,
                            onPress: () =>
                                onChallenge(e.timeMs, e.nickname),
                            child: Text(l10n.mathChallenge),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (controller.entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Text(l10n.commonNoData),
                    ),
                ],
              ),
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
}

/// 排行榜条目（用时由榜单分数反推）。
class MathRankEntry {
  const MathRankEntry({
    required this.rank,
    required this.nickname,
    required this.score,
    required this.timeMs,
  });

  final int rank;
  final String nickname;
  final int score;
  final int timeMs;
}

class MathDuelLeaderboardController extends ChangeNotifier {
  MathDuelLeaderboardController({LeaderboardRepository? repository})
      : _repository = repository ?? LeaderboardRepository();

  final LeaderboardRepository _repository;
  MathDuelLeaderboardState _state = const MathDuelLeaderboardState(loading: true);
  MathDuelLeaderboardState get state => _state;
  List<MathRankEntry> _entries = [];
  List<MathRankEntry> get entries => List.unmodifiable(_entries);

  Future<void> load() async {
    try {
      final result = await _repository.load();
      _entries = result.list.map((e) {
        final timeMs = MathDuelController.elapsedMsFromScore(e.score);
        return MathRankEntry(
          rank: e.rank,
          nickname: e.nickname,
          score: e.score,
          timeMs: timeMs,
        );
      }).toList()
        ..sort((a, b) => a.timeMs.compareTo(b.timeMs));
      for (var i = 0; i < _entries.length; i++) {
        _entries[i] = MathRankEntry(
          rank: i + 1,
          nickname: _entries[i].nickname,
          score: _entries[i].score,
          timeMs: _entries[i].timeMs,
        );
      }
      _state = const MathDuelLeaderboardState();
      notifyListeners();
    } catch (e) {
      _state = MathDuelLeaderboardState(errorMessage: '$e');
      notifyListeners();
    }
  }
}

class MathDuelLeaderboardState {
  const MathDuelLeaderboardState({this.loading = false, this.errorMessage});

  final bool loading;
  final String? errorMessage;
}
