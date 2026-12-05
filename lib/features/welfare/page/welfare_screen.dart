import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratcher/scratcher.dart';

import '../../../l10n/app_localizations.dart';
import '../controller/welfare_controller.dart';
import '../model/welfare_state.dart';
import '../widget/welfare_coin.dart';
import '../widget/welfare_prize_dialog.dart';
import '../widget/welfare_prize_preview.dart';
import '../widget/welfare_records_dialog.dart';
import '../widget/welfare_tip_bubble.dart';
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
    with SingleTickerProviderStateMixin {
  static const _particleColors = [
    Colors.yellow,
    Colors.purple,
    Colors.pink,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.cyan,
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
    _handController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _Constants.handAnimMs),
    )..repeat();
    _handAnimation = Tween<double>(
      begin: _Constants.handBegin,
      end: _Constants.handEnd,
    ).animate(
      CurvedAnimation(parent: _handController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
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
        showDialog(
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
    showDialog(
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
      final radius = _Constants.particleRadius +
          random.nextDouble() * _Constants.particleRadiusJitter;
      final speed = _Constants.particleSpeed +
          random.nextDouble() * _Constants.particleSpeedJitter;
      _particles.add(
        _ScratchParticle(
          origin: position + Offset(radius * cos(angle), radius * sin(angle)),
          color: _particleColors[random.nextInt(_particleColors.length)],
          createdAt: now,
          dx: speed * cos(angle),
          dy: speed * sin(angle),
          size: random.nextDouble() * _Constants.particleSizeJitter +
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

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_Constants.bgStart, _Constants.bgMid, _Constants.bgEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: state.loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: _Constants.horizontalPadding,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: _Constants.smallGap),
                      WelfareTopBar(
                        onReset: controller.resetAll,
                        onRecords: () => _showRecords(controller),
                      ),
                      const WelfareLogo(),
                      WelfareTipBubble(data: controller.tipData),
                      const SizedBox(height: _Constants.sectionGap),
                      _buildScratchCard(controller, state),
                      const SizedBox(height: _Constants.fieldGap),
                      Text(
                        l10n.welfarePrizeListHint,
                        style: const TextStyle(
                          fontSize: _Constants.hintFontSize,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: _Constants.fieldGap),
                      WelfarePrizePreview(data: controller.prizePreviewData),
                      const SizedBox(height: _Constants.fieldGap),
                      Text(
                        l10n.welfareDailyChanceHint,
                        style: const TextStyle(
                          fontSize: _Constants.deadlineFontSize,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        l10n.welfareActivityPeriod,
                        style: const TextStyle(
                          fontSize: _Constants.tinyFontSize,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: _Constants.sectionGap),
                      Container(key: _tasksKey, child: _buildTasksSection(l10n)),
                      if (state.hasScratchedToday) ...[
                        const SizedBox(height: _Constants.sectionGap),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _Constants.accentColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  _Constants.shareButtonRadius,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: _Constants.shareButtonPadding,
                              ),
                            ),
                            child: Text(
                              l10n.welfareShare,
                              style: const TextStyle(
                                fontSize: _Constants.shareFontSize,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: _Constants.sectionGap),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildScratchCard(WelfareController controller, WelfareState state) {
    if (state.hasScratchedToday) return _buildCompletedCard(state);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_Constants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: _Constants.cardShadowAlpha),
            blurRadius: _Constants.cardShadowBlur,
            offset: const Offset(0, _Constants.cardShadowOffsetY),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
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
                    color: _Constants.accentColor,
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
          const SizedBox(height: _Constants.cardBottomGap),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(WelfareState state) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: _Constants.accentColor,
        borderRadius: BorderRadius.circular(_Constants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: _Constants.cardShadowAlpha),
            blurRadius: _Constants.cardShadowBlur,
            offset: const Offset(0, _Constants.cardShadowOffsetY),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: _Constants.completedTopGap),
          Text(
            l10n.welfareCompletedTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: _Constants.completedTitleFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: _Constants.fieldGap),
          OutlinedButton(
            onPressed: _scrollToTasks,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_Constants.pillRadius),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: _Constants.moreChancesHorizontalPadding,
                vertical: _Constants.smallGap,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.welfareMoreChances,
              style: const TextStyle(color: Colors.white, fontSize: _Constants.hintFontSize),
            ),
          ),
          const SizedBox(height: _Constants.cardBottomGap),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _Constants.horizontalPadding,
            ),
            child: Row(
              children: const [
                SizedBox(width: 10),
                Expanded(child: Divider(color: Colors.white54, height: 1)),
                SizedBox(width: 10),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _Constants.horizontalPadding,
              vertical: _Constants.cardBottomGap,
            ),
            child: Row(
              children: [
                Container(
                  width: _Constants.completedCoinBox,
                  height: _Constants.completedCoinBox,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(_Constants.smallRadius),
                  ),
                  child: Center(
                    child: WelfareCoin(
                      number: state.todayCoin,
                      size: _Constants.completedCoinSize,
                      showConfetti: false,
                    ),
                  ),
                ),
                const SizedBox(width: _Constants.fieldGap),
                Expanded(
                  child: Text(
                    l10n.welfareCongrats(widget.userName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: _Constants.completedNameFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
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
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: _Constants.watermarkOpacity,
            child: GridView.count(
              crossAxisCount: _Constants.watermarkColumns,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(
                _Constants.watermarkCount,
                (i) => Center(
                  child: Transform.rotate(
                    angle: _Constants.watermarkAngle,
                    child: Text(
                      l10n.welfareWatermark,
                      style: const TextStyle(
                        fontSize: _Constants.watermarkFontSize,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 4,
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
                  child: const Icon(
                    Icons.touch_app,
                    size: _Constants.handIconSize,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: _Constants.dividerGap),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: _Constants.scratchLabelHorizontalPadding,
                  vertical: _Constants.scratchLabelVerticalPadding,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(
                    alpha: _Constants.scratchLabelAlpha,
                  ),
                  borderRadius: BorderRadius.circular(_Constants.pillRadius),
                ),
                child: Text(
                  l10n.welfareScratchArea,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: _Constants.scratchLabelFontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrizeReveal(WelfareState state) {
    final coin =
        state.hasScratchedToday ? state.todayCoin : state.pendingCoin;
    return Container(
      color: _Constants.revealColor,
      child: Center(
        child: WelfareCoin(
          number: coin,
          size: _Constants.revealCoinSize,
          showConfetti: state.hasScratchedToday,
        ),
      ),
    );
  }

  Widget _buildTasksSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.welfareTasksTitle,
              style: const TextStyle(
                fontSize: _Constants.tasksTitleFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              l10n.welfareHistoryTasks,
              style: const TextStyle(
                fontSize: _Constants.fieldGap,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: _Constants.fieldGap),
        WelfareTaskCard(title: l10n.welfareTaskShareL60),
        const SizedBox(height: _Constants.smallGap),
        WelfareTaskCard(title: l10n.welfareTaskShareNov),
      ],
    );
  }
}

abstract class _Constants {
  static const int handAnimMs = 2200;
  static const double handBegin = -70;
  static const double handEnd = 70;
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
  static const Color bgStart = Color(0xFFFFF6EC);
  static const Color bgMid = Color(0xFFFFE6CC);
  static const Color bgEnd = Color(0xFFFFF7F0);
  static const Color accentColor = Color(0xFFF0531F);
  static const double horizontalPadding = 20;
  static const double smallGap = 8;
  static const double sectionGap = 24;
  static const double fieldGap = 16;
  static const double hintFontSize = 13;
  static const double deadlineFontSize = 12;
  static const double tinyFontSize = 11;
  static const double cardRadius = 18;
  static const double cardShadowAlpha = 0.12;
  static const double cardShadowBlur = 16;
  static const double cardShadowOffsetY = 8;
  static const double scratchHeight = 250;
  static const double brushSize = 34;
  static const double scratchThreshold = 45;
  static const int fadeAnimMs = 200;
  static const double cardBottomGap = 22;
  static const double completedTopGap = 48;
  static const double completedTitleFontSize = 20;
  static const double pillRadius = 24;
  static const double moreChancesHorizontalPadding = 20;
  static const double completedCoinBox = 72;
  static const double completedCoinSize = 52;
  static const double completedNameFontSize = 17;
  static const double smallRadius = 8;
  static const double shareButtonRadius = 28;
  static const double shareButtonPadding = 16;
  static const double shareFontSize = 16;
  static const double watermarkOpacity = 0.10;
  static const int watermarkColumns = 3;
  static const int watermarkCount = 12;
  static const double watermarkAngle = -0.5;
  static const double watermarkFontSize = 42;
  static const double handIconSize = 54;
  static const double dividerGap = 6;
  static const double scratchLabelHorizontalPadding = 16;
  static const double scratchLabelVerticalPadding = 5;
  static const double scratchLabelAlpha = 0.22;
  static const double scratchLabelFontSize = 17;
  static const Color revealColor = Color(0xFFFFF0E2);
  static const double revealCoinSize = 118;
  static const double tasksTitleFontSize = 18;
}
