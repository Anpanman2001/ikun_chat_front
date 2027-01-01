import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratcher/scratcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../controller/welfare_controller.dart';
import '../model/welfare_state.dart';
import '../model/welfare_task.dart';
import '../widget/welfare_coin.dart';
import '../widget/welfare_hero_card.dart';
import '../widget/welfare_prize_dialog.dart';
import '../widget/welfare_prize_preview.dart';
import '../widget/welfare_records_dialog.dart';
import '../widget/welfare_widgets.dart';

class _ScratchParticle {
  final Offset origin;
  final Color color;
  final DateTime createdAt;
  final double dx;
  final double dy;
  final double size;

  const _ScratchParticle({
    required this.origin,
    required this.color,
    required this.createdAt,
    required this.dx,
    required this.dy,
    required this.size,
  });
}

/// 福利签到页入口：注入 Controller。
class WelfareScreen extends StatelessWidget {
  final String userName;

  const WelfareScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WelfareController(),
      child: WelfareView(userName: userName),
    );
  }
}

/// 福利签到页视图：只负责刮卡交互、动画与渲染。
class WelfareView extends StatefulWidget {
  final String userName;

  const WelfareView({super.key, required this.userName});

  @override
  State<WelfareView> createState() => _WelfareViewState();
}

class _WelfareViewState extends State<WelfareView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  List<Color> get _particleColors => [
    context.appColor(AppColorSet.fillPrimary),
    context.appColor(AppColorSet.fillPrimaryStrong),
    context.appColor(AppColorSet.warning),
    context.appColor(AppColorSet.info),
    context.appColor(AppColorSet.success),
    context.appColor(AppColorSet.fillDanger),
    context.appColor(AppColorSet.gold),
    context.appColor(AppColorSet.fillPrimarySubtle),
  ];

  final _scratchKey = GlobalKey<ScratcherState>();
  final _tasksKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final List<_ScratchParticle> _particles = [];
  Offset? _lastParticlePos;

  late AnimationController _handController;
  late Animation<double> _handAnimation;
  bool _hasStartedScratch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _handController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _Constants.handAnimMs),
    )..repeat(reverse: true);
    _handAnimation =
        Tween<double>(
          begin: _Constants.handBegin,
          end: _Constants.handEnd,
        ).animate(
          CurvedAnimation(parent: _handController, curve: Curves.easeInOut),
        );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    context.read<WelfareController>().refreshIfDateChanged();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _handController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncState(WelfareState state) {
    if (!state.prizeWon &&
        !state.resetRequested &&
        state.notice == null &&
        state.actionError == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<WelfareController>();
      final current = controller.state;

      if (current.prizeWon) {
        controller.clearPrizeWon();
        _scratchKey.currentState?.reveal();
        showDialog<void>(
          context: context,
          barrierDismissible: true,
          builder: (ctx) =>
              WelfarePrizeDialog(data: controller.prizeDialogData),
        );
      }
      if (current.resetRequested) {
        controller.clearResetRequested();
        setState(() {
          _hasStartedScratch = false;
          _particles.clear();
          _lastParticlePos = null;
        });
        _scratchKey.currentState?.reset();
      }
      if (current.notice != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(current.notice!)));
        controller.clearNotice();
      }
      if (current.actionError != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(current.actionError!)));
        controller.clearActionError();
      }
    });
  }

  void _scrollToTasks() {
    final context = _tasksKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: _Constants.scrollAnimMs),
      curve: Curves.easeInOut,
    );
  }

  void _showRecords(WelfareController controller) {
    showDialog<void>(
      context: context,
      builder: (ctx) => WelfareRecordsDialog(records: controller.recordRows),
    );
  }

  void _spawnParticles(Offset position, bool hasScratchedToday) {
    if (hasScratchedToday) return;
    if (_lastParticlePos != null &&
        (position - _lastParticlePos!).distance < _Constants.spawnDistance) {
      return;
    }
    _lastParticlePos = position;
    final now = DateTime.now();
    final random = Random();
    for (var i = 0; i < _Constants.particlesPerMove; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final radius =
          _Constants.particleRadius +
          random.nextDouble() * _Constants.particleRadiusJitter;
      final speed =
          _Constants.particleSpeed +
          random.nextDouble() * _Constants.particleSpeedJitter;
      _particles.add(
        _ScratchParticle(
          origin: position + Offset(radius * cos(angle), radius * sin(angle)),
          color: _particleColors[random.nextInt(_particleColors.length)],
          createdAt: now,
          dx: speed * cos(angle),
          dy: speed * sin(angle),
          size:
              random.nextDouble() * _Constants.particleSizeJitter +
              _Constants.particleSize,
        ),
      );
    }
    if (_particles.length > _Constants.maxParticles) {
      _particles.removeRange(0, _particles.length - _Constants.maxParticles);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<WelfareController>();
    final state = controller.state;
    _syncState(state);

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: context.appColor(AppColorSet.surface),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            WelfareHeader(
              onBack: () => Navigator.of(context).pop(),
              onRecords: () => _showRecords(controller),
            ),
            Expanded(
              child: ColoredBox(
                color: context.appColor(AppColorSet.background),
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        controller: _scrollController,
                        padding: EdgeInsets.fromLTRB(
                          _Constants.horizontalPadding,
                          AppSpacing.lg,
                          _Constants.horizontalPadding,
                          bottomInset + AppSpacing.xxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            WelfareHeroCard(
                              streak: state.streak,
                              hasScratchedToday: state.hasScratchedToday,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildScratchCard(controller, state),
                            const SizedBox(height: AppSpacing.xl),
                            WelfareSectionHeading(
                              title: l10n.welfarePrizeListHint,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            WelfarePrizePreview(
                              data: controller.prizePreviewData,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _buildHintText(
                              l10n.welfareDailyChanceHint,
                              context.appColor(AppColorSet.textSecondary),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            _buildHintText(
                              l10n.welfareActivityPeriod,
                              context.appColor(AppColorSet.textTertiary),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Container(
                              key: _tasksKey,
                              child: _buildTasksSection(l10n, controller),
                            ),
                            if (state.hasScratchedToday) ...[
                              const SizedBox(height: AppSpacing.xl),
                              AppButton(
                                label: l10n.welfareShare,
                                expanded: true,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.welfareShareJoy),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHintText(String text, Color color) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: context
          .appTypography(AppFontSet.caption)
          .textStyle
          .copyWith(color: color, fontSize: _Constants.hintFontSize),
    );
  }

  Widget _buildScratchCard(WelfareController controller, WelfareState state) {
    if (state.hasScratchedToday) return _buildCompletedCard(state);

    final l10n = AppLocalizations.of(context);
    final innerRadius = BorderRadius.circular(
      context.appShape(AppShapeSet.radiusLg),
    );
    return Container(
      padding: const EdgeInsets.all(_Constants.cardPadding),
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusXl),
        ),
        border: Border.all(
          color: context.appColor(AppColorSet.border),
          width: context.appShape(AppShapeSet.borderWidthThin),
        ),
        boxShadow: [
          BoxShadow(
            color: context.appColor(AppColorSet.shadow),
            blurRadius: AppSpacing.lg,
            offset: Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: innerRadius,
            child: SizedBox(
              height: _Constants.scratchHeight,
              child: Listener(
                onPointerDown: (event) =>
                    _spawnParticles(event.localPosition, false),
                onPointerMove: (event) =>
                    _spawnParticles(event.localPosition, false),
                child: Stack(
                  children: [
                    Scratcher(
                      key: _scratchKey,
                      brushSize: _Constants.brushSize,
                      threshold: _Constants.scratchThreshold,
                      accuracy: ScratchAccuracy.low,
                      color: context.appColor(AppColorSet.fillPrimary),
                      onScratchStart: () {
                        if (!_hasStartedScratch) {
                          setState(() => _hasStartedScratch = true);
                        }
                      },
                      onChange: controller.onProgressChanged,
                      child: _buildPrizeReveal(state),
                    ),
                    if (_hasStartedScratch && !state.hasScratchedToday)
                      Positioned.fill(child: _buildScratchParticles()),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: (1 - state.progress / 100).clamp(0.0, 1.0),
                          duration: const Duration(
                            milliseconds: _Constants.fadeAnimMs,
                          ),
                          child: _buildCoverHint(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.welfareScratchHint,
            textAlign: TextAlign.center,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  color: context.appColor(AppColorSet.textSecondary),
                  fontSize: _Constants.hintFontSize,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(WelfareState state) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Container(
      height: _Constants.completedCardHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.fillPrimary),
            context.appColor(AppColorSet.fillPrimaryStrong),
          ],
        ),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusXl),
        ),
        boxShadow: [
          BoxShadow(
            color: context
                .appColor(AppColorSet.fillPrimary)
                .withValues(alpha: _Constants.completedShadowAlpha),
            blurRadius: AppSpacing.xl,
            offset: Offset(0, AppSpacing.sm),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: _Constants.decorLeft,
            top: -AppSpacing.lg,
            child: _GlowCircle(
              size: _Constants.decorLargeSize,
              opacity: _Constants.decorAlpha,
            ),
          ),
          Positioned(
            left: _Constants.decorLeft + AppSpacing.xl,
            top: _Constants.decorSmallTop,
            child: _GlowCircle(
              size: _Constants.decorSmallSize,
              opacity: _Constants.decorSmallAlpha,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              _Constants.completedTopPadding,
              AppSpacing.lg,
              _Constants.completedBottomPadding,
            ),
            child: Column(
              children: [
                Text(
                  l10n.welfareCompletedTitle,
                  style: context
                      .appTypography(AppFontSet.title)
                      .textStyle
                      .copyWith(
                        fontSize: _Constants.completedTitleFontSize,
                        fontWeight: FontWeight.w700,
                        color: onPrimary,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                _MoreChancesButton(onTap: _scrollToTasks),
                const Spacer(),
                Divider(
                  color: onPrimary.withValues(alpha: _Constants.dividerAlpha),
                  height: _Constants.dividerHeight,
                  thickness: _Constants.dividerHeight,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Container(
                      width: _Constants.completedCoinBox,
                      height: _Constants.completedCoinBox,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.appColor(AppColorSet.surface),
                        borderRadius: BorderRadius.circular(
                          context.appShape(AppShapeSet.radiusMd),
                        ),
                      ),
                      child: WelfareCoin(
                        number: state.todayCoin,
                        size: _Constants.completedCoinSize,
                        showConfetti: false,
                        gold: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + AppSpacing.xs / 2),
                    Expanded(
                      child: Text(
                        l10n.welfareCongrats(widget.userName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.titleSmall)
                            .textStyle
                            .copyWith(
                              fontSize: _Constants.completedCongratsFontSize,
                              fontWeight: FontWeight.w700,
                              color: onPrimary,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScratchParticles() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _handController,
        builder: (context, _) {
          final now = DateTime.now();
          _particles.removeWhere(
            (p) =>
                now.difference(p.createdAt).inMilliseconds >
                _Constants.particleLifeMs,
          );
          return Stack(
            children: _particles.map((p) {
              final elapsed =
                  now.difference(p.createdAt).inMilliseconds /
                  _Constants.particleLifeMs;
              final life = (1 - elapsed).clamp(0.0, 1.0);
              return Positioned(
                left: p.origin.dx + p.dx * elapsed,
                top: p.origin.dy + p.dy * elapsed,
                child: Opacity(
                  opacity: life * _Constants.particleOpacity,
                  child: Container(
                    width: p.size,
                    height: p.size,
                    decoration: BoxDecoration(
                      color: p.color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: p.color.withValues(
                            alpha: _Constants.particleGlowAlpha,
                          ),
                          blurRadius: _Constants.particleGlowBlur,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildCoverHint() {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: _Constants.watermarkOpacity,
            child: GridView.count(
              crossAxisCount: _Constants.watermarkColumns,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.md),
              children: List.generate(
                _Constants.watermarkCount,
                (i) => Center(
                  child: Transform.rotate(
                    angle: _Constants.watermarkAngle,
                    child: Text(
                      l10n.welfareWatermark,
                      style: context
                          .appTypography(AppFontSet.overline)
                          .textStyle
                          .copyWith(
                            fontSize: _Constants.watermarkFontSize,
                            height: 1,
                            color: onPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedOpacity(
                opacity: _hasStartedScratch ? 0 : 1,
                duration: const Duration(milliseconds: _Constants.fadeAnimMs),
                child: AnimatedBuilder(
                  animation: _handAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(_handAnimation.value, 0),
                      child: child,
                    );
                  },
                  child: Container(
                    width: _Constants.handRingSize,
                    height: _Constants.handRingSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: onPrimary.withValues(
                          alpha: _Constants.handRingAlpha,
                        ),
                        width: _Constants.handRingWidth,
                      ),
                    ),
                    child: Icon(
                      Icons.touch_app,
                      size: _Constants.handIconSize,
                      color: onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: _Constants.scratchLabelHorizontalPadding,
                  vertical: _Constants.scratchLabelVerticalPadding,
                ),
                decoration: BoxDecoration(
                  color: onPrimary.withValues(
                    alpha: _Constants.scratchLabelAlpha,
                  ),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusPill),
                  ),
                ),
                child: Text(
                  l10n.welfareScratchArea,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(color: onPrimary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrizeReveal(WelfareState state) {
    final coin = state.hasScratchedToday ? state.todayCoin : state.pendingCoin;
    return Container(
      color: context.appColor(AppColorSet.fillPrimarySubtle),
      child: Center(
        child: WelfareCoin(
          number: coin,
          size: _Constants.revealCoinSize,
          showConfetti: state.hasScratchedToday,
        ),
      ),
    );
  }

  void _claimTask(WelfareController controller, WelfareTask task) {
    controller.claimTask(task);
  }

  Widget _buildTasksSection(
    AppLocalizations l10n,
    WelfareController controller,
  ) {
    final remoteTasks = controller.tasks;
    final fallback = [
      WelfareTask(
        id: '',
        title: l10n.welfareTaskShareL60,
        points: 0,
        claimed: true,
      ),
      WelfareTask(
        id: '',
        title: l10n.welfareTaskShareNov,
        points: 0,
        claimed: true,
      ),
    ];
    final tasks = remoteTasks.isEmpty ? fallback : remoteTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WelfareSectionHeading(
          title: l10n.welfareTasksTitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.welfareHistoryTasks,
                style: context
                    .appTypography(AppFontSet.bodySmall)
                    .textStyle
                    .copyWith(
                      fontSize: _Constants.historyFontSize,
                      color: context.appColor(AppColorSet.textSecondary),
                    ),
              ),
              Icon(
                AppIcons.chevronRight,
                size: _Constants.historyArrowSize,
                color: context.appColor(AppColorSet.textTertiary),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final task in tasks) ...[
          WelfareTaskCard(
            title: task.title,
            claimed: task.claimed,
            onClaim: task.claimed ? null : () => _claimTask(controller, task),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context
            .appColor(AppColorSet.textOnPrimary)
            .withValues(alpha: opacity),
      ),
    );
  }
}

class _MoreChancesButton extends StatelessWidget {
  const _MoreChancesButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final radius = BorderRadius.circular(
      context.appShape(AppShapeSet.radiusPill),
    );
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: _Constants.moreChancesHeight,
          padding: const EdgeInsets.symmetric(
            horizontal: _Constants.moreChancesHorizontalPadding,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: onPrimary.withValues(alpha: _Constants.buttonBorderAlpha),
              width: context.appShape(AppShapeSet.borderWidth),
            ),
          ),
          child: Text(
            l10n.welfareMoreChances,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  fontSize: _Constants.moreChancesFontSize,
                  fontWeight: FontWeight.w600,
                  color: onPrimary,
                ),
          ),
        ),
      ),
    );
  }
}

abstract class _Constants {
  static const int handAnimMs = 2200;
  static const double handBegin = -40;
  static const double handEnd = 40;
  static const int scrollAnimMs = 400;
  static const double spawnDistance = 18;
  static const int particlesPerMove = 2;
  static const double particleRadius = 16;
  static const double particleRadiusJitter = 10;
  static const double particleSpeed = 14;
  static const double particleSpeedJitter = 14;
  static const double particleSizeJitter = 5;
  static const double particleSize = 4;
  static const int maxParticles = 80;
  static const int particleLifeMs = 1000;
  static const double particleOpacity = 0.95;
  static const double particleGlowAlpha = 0.6;
  static const double particleGlowBlur = 8;
  static const double horizontalPadding = 16;
  static const double hintFontSize = 11;
  static const double scratchHeight = 184;
  static const double cardPadding = 12;
  static const double brushSize = 34;
  static const double scratchThreshold = 45;
  static const int fadeAnimMs = 200;
  static const double completedCardHeight = 236;
  static const double completedTitleFontSize = 18;
  static const double completedCongratsFontSize = 16;
  static const double completedTopPadding = 22;
  static const double completedBottomPadding = 24;
  static const double completedShadowAlpha = 0.25;
  static const double completedCoinBox = 44;
  static const double completedCoinSize = 34;
  static const double dividerAlpha = 0.3;
  static const double dividerHeight = 1;
  static const double buttonBorderAlpha = 0.6;
  static const double moreChancesHeight = 28;
  static const double moreChancesHorizontalPadding = 14;
  static const double moreChancesFontSize = 12;
  static const double decorLeft = 220;
  static const double decorLargeSize = 110;
  static const double decorSmallSize = 60;
  static const double decorSmallTop = 96;
  static const double decorAlpha = 0.1;
  static const double decorSmallAlpha = 0.08;
  static const double watermarkOpacity = 0.13;
  static const int watermarkColumns = 3;
  static const int watermarkCount = 12;
  static const double watermarkAngle = -0.35;
  static const double watermarkFontSize = 22;
  static const double handRingSize = 64;
  static const double handRingAlpha = 0.45;
  static const double handRingWidth = 1.5;
  static const double handIconSize = 32;
  static const double scratchLabelHorizontalPadding = 12;
  static const double scratchLabelVerticalPadding = 4;
  static const double scratchLabelAlpha = 0.22;
  static const double revealCoinSize = 104;
  static const double historyFontSize = 12;
  static const double historyArrowSize = 14;
}
