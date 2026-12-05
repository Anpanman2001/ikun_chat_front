import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratcher/scratcher.dart';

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
      duration: const Duration(milliseconds: 2200),
    )..repeat();
    _handAnimation = Tween<double>(begin: -70, end: 70).animate(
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
          builder: (ctx) => WelfarePrizeDialog(
            data: controller.prizeDialogData,
          ),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(current.notice!)),
        );
        controller.clearNotice();
      }
      if (current.actionError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(current.actionError!)),
        );
        controller.clearActionError();
      }
    });
  }

  void _scrollToTasks() {
    final context = _tasksKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _showRecords(WelfareController controller) {
    showDialog(
      context: context,
      builder: (ctx) =>
          WelfareRecordsDialog(records: controller.recordRows),
    );
  }

  void _spawnParticles(Offset position, bool hasScratchedToday) {
    if (hasScratchedToday) return;
    if (_lastParticlePos != null &&
        (position - _lastParticlePos!).distance < 18) {
      return;
    }
    _lastParticlePos = position;
    final now = DateTime.now();
    final random = Random();
    for (var i = 0; i < 2; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final radius = 16 + random.nextDouble() * 10;
      final speed = 14 + random.nextDouble() * 14;
      _particles.add(
        _ScratchParticle(
          origin: position + Offset(radius * cos(angle), radius * sin(angle)),
          color: _particleColors[random.nextInt(_particleColors.length)],
          createdAt: now,
          dx: speed * cos(angle),
          dy: speed * sin(angle),
          size: random.nextDouble() * 5 + 4,
        ),
      );
    }
    if (_particles.length > 80) {
      _particles.removeRange(0, _particles.length - 80);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WelfareController>();
    final state = controller.state;
    _syncState(state);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF6EC), Color(0xFFFFE6CC), Color(0xFFFFF7F0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: state.loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      WelfareTopBar(
                        onReset: controller.resetAll,
                        onRecords: () => _showRecords(controller),
                      ),
                      const WelfareLogo(),
                      WelfareTipBubble(data: controller.tipData),
                      const SizedBox(height: 18),
                      _buildScratchCard(controller, state),
                      const SizedBox(height: 16),
                      const Text(
                        '有机会刮出以下奖品',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      WelfarePrizePreview(data: controller.prizePreviewData),
                      const SizedBox(height: 14),
                      const Text(
                        '每日1次抽奖机会，详见活动规则',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Text(
                        '本次活动时间：2026年7月1日-2026年12月31日',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      Container(key: _tasksKey, child: _buildTasksSection()),
                      if (state.hasScratchedToday) ...[
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF0531F),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              '分享给好友',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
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
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 250,
            child: Listener(
              onPointerDown: (event) =>
                  _spawnParticles(event.localPosition, false),
              onPointerMove: (event) =>
                  _spawnParticles(event.localPosition, false),
              child: Stack(
                children: [
                  Scratcher(
                    key: _scratchKey,
                    brushSize: 34,
                    threshold: 45,
                    accuracy: ScratchAccuracy.low,
                    color: const Color(0xFFF0531F),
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
                        duration: const Duration(milliseconds: 200),
                        child: _buildCoverHint(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget _buildCompletedCard(WelfareState state) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0531F),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: 48),
          const Text(
            '今日份快乐已送达',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: _scrollToTasks,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              '获得更多抽奖机会',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: const [
                SizedBox(width: 10),
                Expanded(child: Divider(color: Colors.white54, height: 1)),
                SizedBox(width: 10),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: WelfareCoin(
                      number: state.todayCoin,
                      size: 52,
                      showConfetti: false,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    '恭喜！${widget.userName}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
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
            (p) => now.difference(p.createdAt).inMilliseconds > 1000,
          );
          return Stack(
            children: _particles.map((p) {
              final elapsed =
                  now.difference(p.createdAt).inMilliseconds / 1000.0;
              final life = (1 - elapsed).clamp(0.0, 1.0);
              return Positioned(
                left: p.origin.dx + p.dx * elapsed,
                top: p.origin.dy + p.dy * elapsed,
                child: Opacity(
                  opacity: life * 0.95,
                  child: Container(
                    width: p.size,
                    height: p.size,
                    decoration: BoxDecoration(
                      color: p.color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: p.color.withValues(alpha: 0.6),
                          blurRadius: 8,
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
    return Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: 0.10,
            child: GridView.count(
              crossAxisCount: 3,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(
                12,
                (i) => Center(
                  child: Transform.rotate(
                    angle: -0.5,
                    child: const Text(
                      'ONVO',
                      style: TextStyle(
                        fontSize: 42,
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
                duration: const Duration(milliseconds: 200),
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
                    size: 54,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '刮奖区',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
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
    final coin = state.hasScratchedToday ? state.todayCoin : state.pendingCoin;
    return Container(
      color: const Color(0xFFFFF0E2),
      child: Center(
        child: WelfareCoin(
          number: coin,
          size: 118,
          showConfetti: state.hasScratchedToday,
        ),
      ),
    );
  }

  Widget _buildTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              '做任务领福利',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('历史任务', style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 14),
        const WelfareTaskCard(title: '分享L60交付12万台海报'),
        const SizedBox(height: 12),
        const WelfareTaskCard(title: '分享11月交付量海报'),
      ],
    );
  }
}
