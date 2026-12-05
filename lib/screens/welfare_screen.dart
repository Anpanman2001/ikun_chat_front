import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// 福利签到页：模仿乐道 App「每日乐到」刮刮卡玩法
class WelfareScreen extends StatefulWidget {
  final String userName;

  const WelfareScreen({super.key, required this.userName});

  @override
  State<WelfareScreen> createState() => _WelfareScreenState();
}

class _WelfareScreenState extends State<WelfareScreen>
    with SingleTickerProviderStateMixin {
  static const _keyLastDate = 'welfare_last_scratch_date';
  static const _keyStreak = 'welfare_streak';
  static const _keyRecords = 'welfare_records';

  static const List<Map<String, String>> _prizePool = [
    {'name': '25.88 元加电补贴', 'icon': '⚡', 'coin': '25'},
    {'name': '18.88 元加电补贴', 'icon': '⚡', 'coin': '18'},
    {'name': '15.88 元加电补贴', 'icon': '⚡', 'coin': '15'},
    {'name': '12.88 元加电补贴', 'icon': '⚡', 'coin': '12'},
    {'name': '5幸运好礼积分', 'icon': '🪙', 'coin': '5'},
    {'name': '10幸运好礼积分', 'icon': '🪙', 'coin': '10'},
    {'name': '20幸运好礼积分', 'icon': '🪙', 'coin': '20'},
    {'name': '谢谢参与，明天再来', 'icon': '🍀', 'coin': '0'},
  ];

  static const List<String> _previewAmounts = [
    '25.88',
    '18.88',
    '15.88',
    '12.88',
  ];

  final _scratchKey = GlobalKey<ScratcherState>();
  final _tasksKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  final Random _random = Random();
  late AnimationController _handController;
  late Animation<double> _handAnimation;
  final List<_ScratchParticle> _particles = [];
  Offset? _lastParticlePos;

  bool _loading = true;
  bool _hasScratchedToday = false;
  bool _hasStartedScratch = false;
  bool _settling = false;
  String _todayPrize = '';
  String _todayCoin = '5';
  int _streak = 0;
  String? _lastScratchDate;
  List<Map<String, dynamic>> _records = [];
  String _pendingPrize = '';
  String _pendingCoin = '5';
  double _progress = 0;

  static String get _today => DateTime.now().toString().substring(0, 10);
  static String get _yesterday => DateTime.now()
      .subtract(const Duration(days: 1))
      .toString()
      .substring(0, 10);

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
    _loadState();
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

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_keyLastDate);
    final recordsJson = prefs.getString(_keyRecords) ?? '[]';
    List<Map<String, dynamic>> records = [];
    try {
      records = (jsonDecode(recordsJson) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {}

    final hasScratched = lastDate == _today;
    String todayPrize = '';
    String todayCoin = '5';
    if (hasScratched) {
      for (final r in records) {
        if (r['date'] == _today) {
          todayPrize = r['prize'] as String? ?? '';
          todayCoin = r['coin'] as String? ?? '5';
          break;
        }
      }
    }

    final next = _prizePool[_random.nextInt(_prizePool.length)];
    if (!mounted) return;
    setState(() {
      _streak = prefs.getInt(_keyStreak) ?? 0;
      _lastScratchDate = lastDate;
      _records = records;
      _hasScratchedToday = hasScratched;
      _todayPrize = todayPrize;
      _todayCoin = todayCoin;
      _pendingPrize = next['name']!;
      _pendingCoin = next['coin']!;
      _loading = false;
    });
  }

  /// 临时调试用：清除签到状态并重置刮刮卡
  Future<void> _resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastDate);
    await prefs.remove(_keyStreak);
    await prefs.remove(_keyRecords);

    final next = _prizePool[_random.nextInt(_prizePool.length)];
    if (!mounted) return;
    setState(() {
      _streak = 0;
      _lastScratchDate = null;
      _records = [];
      _hasScratchedToday = false;
      _todayPrize = '';
      _todayCoin = '5';
      _pendingPrize = next['name']!;
      _pendingCoin = next['coin']!;
      _progress = 0;
      _settling = false;
      _hasStartedScratch = false;
      _particles.clear();
      _lastParticlePos = null;
    });
    _scratchKey.currentState?.reset();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已重置今日刮卡与签到数据')));
  }

  void _onProgressChanged(double value) {
    if (_settling || _hasScratchedToday) return;
    setState(() => _progress = value);
    if (value >= 45) {
      _settling = true;
      // 先同步更新 UI 状态，立即弹出奖品弹窗，再做持久化
      final newStreak = _lastScratchDate == _yesterday ? _streak + 1 : 1;
      setState(() {
        _hasScratchedToday = true;
        _todayPrize = _pendingPrize;
        _todayCoin = _pendingCoin;
        _streak = newStreak;
        _progress = 100;
      });
      _showPrizeDialog();
      _scratchKey.currentState?.reveal();
      _persistRecord();
    }
  }

  Future<void> _persistRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_keyLastDate);
    final newStreak = lastDate == _yesterday ? _streak : _streak;

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final record = <String, dynamic>{
      'date': _today,
      'time': timeStr,
      'prize': _todayPrize,
      'coin': _todayCoin,
      'icon': _todayPrize.contains('积分') ? '🪙' : '⚡',
    };
    final records = [record, ..._records];

    await prefs.setString(_keyLastDate, _today);
    await prefs.setInt(_keyStreak, newStreak);
    await prefs.setString(_keyRecords, jsonEncode(records));

    if (!mounted) return;
    setState(() => _records = records);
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
                _buildCoin(_todayCoin, size: 90, showConfetti: true),
                const SizedBox(height: 20),
                const Text(
                  '恭喜你获得',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Text(
                  _todayPrize,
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
                  '再连续抽奖 ${7 - _streak} 天，得1次额外抽奖机会！',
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
              if (_records.isEmpty)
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
                    itemCount: _records.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final r = _records[i];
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
          child: _loading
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
                      if (_hasScratchedToday) ...[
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

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: _resetAll,
          child: const Icon(Icons.restart_alt, size: 20, color: Colors.grey),
        ),
        GestureDetector(
          onTap: _showRecords,
          child: const Text(
            '抽奖记录',
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 46,
            fontWeight: FontWeight.w900,
            color: Color(0xFF4A4A4A),
            letterSpacing: 2,
          ),
          children: const [
            TextSpan(text: '每日'),
            TextSpan(
              text: '乐',
              style: TextStyle(
                color: Color(0xFFF14E1F),
                fontSize: 50,
                shadows: [
                  Shadow(
                    color: Color(0xFFB83300),
                    offset: Offset(1, 3),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            TextSpan(text: '到'),
          ],
        ),
      ),
    );
  }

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
            '再连续抽奖 ${7 - _streak} 天，得1次额外抽奖机会！',
            style: const TextStyle(fontSize: 14, color: Color(0xFFE85D2A)),
          ),
          const SizedBox(height: 3),
          Text(
            _hasScratchedToday ? '今日机会已用完' : '今日可刮：1张普通通卡',
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildScratchCard() {
    if (_hasScratchedToday) return _buildCompletedCard();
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
                    onChange: _onProgressChanged,
                    child: _buildPrizeReveal(),
                  ),
                  if (_hasStartedScratch && !_hasScratchedToday)
                    Positioned.fill(child: _buildScratchParticles()),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: (1 - _progress / 100).clamp(0.0, 1.0),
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
                      _todayCoin,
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
    if (_hasScratchedToday) return;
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
    final coin = _hasScratchedToday ? _todayCoin : _pendingCoin;
    return Container(
      color: const Color(0xFFFFF0E2),
      child: Center(
        child: _buildCoin(coin, size: 118, showConfetti: _hasScratchedToday),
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

  Widget _buildTaskCard(String title) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD9C0), Color(0xFFFFB98A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.celebration,
                size: 30,
                color: Color(0xFFF14E1F),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '得积分，规则详情 ›',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Text(
                  '需2026/12/04 00:00前完成',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black87,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('领取任务', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
