import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scratcher/scratcher.dart';

import '../controller/welfare_controller.dart';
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

/// 福利签到页视图：负责刮卡交互与动画，签到规则和持久化由 Controller 处理。
class WelfareView extends StatefulWidget {
  final String userName;

  const WelfareView({super.key, required this.userName});

  @override
  State<WelfareView> createState() => _WelfareViewState();
}

class _WelfareViewState extends State<WelfareView>
    with SingleTickerProviderStateMixin {
  static const List<String> _previewAmounts = [
    '25.88',
    '18.88',
    '15.88',
    '12.88',
  ];

  final _scratchKey = GlobalKey<ScratcherState>();
  final _tasksKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _handController;
  late Animation<double> _handAnimation;
  final List<_ScratchParticle> _particles = [];
  Offset? _lastParticlePos;

  bool _hasStartedScratch = false;
  late final WelfareController _controller;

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

    _controller = context.read<WelfareController>();
    _controller.onPrizeWon = () {
      if (!mounted) return;
      _showPrizeDialog();
      _scratchKey.currentState?.reveal();
    };
    _controller.onReset = () {
      if (!mounted) return;
      setState(() {
        _hasStartedScratch = false;
        _particles.clear();
        _lastParticlePos = null;
      });
      _scratchKey.currentState?.reset();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已重置今日刮卡与签到数据')));
    };
  }

  @override
  void dispose() {
    _handController.dispose();
    _scrollController.dispose();
    super.dispose();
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

  void _showPrizeDialog() {
    showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.grey,
                    ),
                  ),
                ),
                _buildCoin(_controller.todayCoin, size: 90, showConfetti: true),
                const SizedBox(height: 20),
                const Text(
                  '恭喜你获得',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  _controller.todayPrize,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text.rich(
                  TextSpan(
                    text: '积分可在惊喜商城兑换各类精品 ',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                    children: [
                      TextSpan(
                        text: '查看奖品',
                        style: TextStyle(
                          color: Color(0xFFF14E1F),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Text(
                  '再连续抽奖 ${7 - _controller.streak} 天，得1次额外抽奖机会！',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      side: const BorderSide(color: Colors.grey),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text(
                      '分享喜悦',
                      style: TextStyle(color: Colors.black87),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRecords() {
    showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '抽奖记录',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_controller.records.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: Text(
                      '暂无记录，快去刮一张吧',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 320,
                  child: ListView.separated(
                    itemCount: _controller.records.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final r = _controller.records[i];
                      return ListTile(
                        dense: true,
                        leading: Text(
                          r['icon'] as String? ?? '🎁',
                          style: const TextStyle(fontSize: 22),
                        ),
                        title: Text(r['prize'] as String? ?? ''),
                        subtitle: Text('${r['date']} ${r['time'] ?? ''}'),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<WelfareController>();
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
          child: _controller.loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildTopBar(),
                      _buildLogo(),
                      _buildTipBubble(),
                      const SizedBox(height: 18),
                      _buildScratchCard(),
                      const SizedBox(height: 16),
                      const Text(
                        '有机会刮出以下奖品',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      _buildPrizePreview(),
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
                      if (_controller.hasScratchedToday) ...[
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

  Widget _buildTopBar() =>
      WelfareTopBar(onReset: _controller.resetAll, onRecords: _showRecords);

  Widget _buildLogo() => const WelfareLogo();

  Widget _buildTipBubble() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '再连续抽奖 ${7 - _controller.streak} 天，得1次额外抽奖机会！',
            style: const TextStyle(fontSize: 14, color: Color(0xFFE85D2A)),
          ),
          const SizedBox(height: 3),
          Text(
            _controller.hasScratchedToday ? '今日机会已用完' : '今日可刮：1张普通通卡',
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildScratchCard() {
    if (_controller.hasScratchedToday) return _buildCompletedCard();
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
              onPointerDown: _onPointerDown,
              onPointerMove: _onPointerMove,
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
                    onChange: _controller.onProgressChanged,
                    child: _buildPrizeReveal(),
                  ),
                  if (_hasStartedScratch && !_controller.hasScratchedToday)
                    Positioned.fill(child: _buildScratchParticles()),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: (1 - _controller.progress / 100).clamp(0.0, 1.0),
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

  Widget _buildCompletedCard() {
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
                    child: _buildCoin(
                      _controller.todayCoin,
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

  /// 刮卡过程中撒出的彩色粒子，随进度渐显并轻微飘动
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

  void _spawnParticles(Offset position) {
    if (_controller.hasScratchedToday) return;
    // 距离过近时跳过，避免粒子过密
    if (_lastParticlePos != null &&
        (position - _lastParticlePos!).distance < 18) {
      return;
    }
    _lastParticlePos = position;
    final now = DateTime.now();
    final random = Random();
    // 每次只生成 2 个粒子，从手指外圈向外扩散，中心不产生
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
    // 限制数量，防止无限增长
    if (_particles.length > 80) {
      _particles.removeRange(0, _particles.length - 80);
    }
    if (mounted) setState(() {});
  }

  void _onPointerDown(PointerDownEvent event) {
    _spawnParticles(event.localPosition);
  }

  void _onPointerMove(PointerMoveEvent event) {
    _spawnParticles(event.localPosition);
  }

  Widget _buildScratchParticles() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _handController,
        builder: (context, _) {
          final now = DateTime.now();
          // 移除超过 1 秒的粒子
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
        // ONVO 水印纹理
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

  Widget _buildPrizeReveal() {
    final coin = _controller.hasScratchedToday ? _controller.todayCoin : _controller.pendingCoin;
    return Container(
      color: const Color(0xFFFFF0E2),
      child: Center(
        child: _buildCoin(coin, size: 118, showConfetti: _controller.hasScratchedToday),
      ),
    );
  }

  Widget _buildCoin(
    String number, {
    required double size,
    required bool showConfetti,
  }) {
    final boxSize = showConfetti ? size * 2 : size;
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showConfetti) ..._buildConfetti(size),
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.35, -0.35),
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF0F0F0),
                  Color(0xFFC8C8C8),
                  Color(0xFF9E9E9E),
                ],
                stops: [0.0, 0.35, 0.75, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 14,
                  offset: const Offset(2, 8),
                ),
                BoxShadow(
                  color: Colors.white,
                  blurRadius: 3,
                  offset: const Offset(-2, -2),
                ),
              ],
              border: Border.all(color: const Color(0xFFD8D8D8), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF8A8A8A),
                    shadows: const [
                      Shadow(color: Colors.white, offset: Offset(0, 1)),
                    ],
                  ),
                ),
                Text(
                  'Blue Sky Coming',
                  style: TextStyle(
                    fontSize: size * 0.075,
                    color: Color(0xFFAAAAAA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildConfetti(double coinSize) {
    final colors = [
      Colors.red,
      Colors.amber,
      Colors.blue,
      Colors.green,
      Colors.pink,
      Colors.orange,
      Colors.teal,
      Colors.purple,
    ];
    final radius = coinSize * 0.95;
    return List.generate(colors.length, (i) {
      final angle = (i / colors.length) * 2 * pi;
      return Positioned(
        left: (radius * cos(angle)).abs() * (cos(angle) < 0 ? -1 : 1),
        top: (radius * sin(angle) * 0.8).abs() * (sin(angle) < 0 ? -1 : 1),
        child: Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: colors[i],
            shape: i.isEven ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: i.isEven ? null : BorderRadius.circular(2),
          ),
        ),
      );
    });
  }

  Widget _buildPrizePreview() {
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _previewAmounts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => Container(
          width: 112,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '加电补贴',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const Spacer(),
              Row(
                children: [
                  Text(
                    '¥${_previewAmounts[i]}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF14E1F),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.bolt, size: 16, color: Color(0xFFF14E1F)),
                ],
              ),
            ],
          ),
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
        _buildTaskCard('分享L60交付12万台海报'),
        const SizedBox(height: 12),
        _buildTaskCard('分享11月交付量海报'),
      ],
    );
  }

  Widget _buildTaskCard(String title) => WelfareTaskCard(title: title);
}
