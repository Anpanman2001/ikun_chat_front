import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 福利刮卡页状态与规则：签到记录、连胜、奖品抽取与本地持久化。
class WelfareController extends ChangeNotifier {
  WelfareController() {
    initialize();
  }

  static const String _keyLastDate = 'welfare_last_scratch_date';
  static const String _keyStreak = 'welfare_streak';
  static const String _keyRecords = 'welfare_records';

  static const List<Map<String, String>> prizePool = [
    {'name': '25.88 元加电补贴', 'icon': '⚡', 'coin': '25'},
    {'name': '18.88 元加电补贴', 'icon': '⚡', 'coin': '18'},
    {'name': '15.88 元加电补贴', 'icon': '⚡', 'coin': '15'},
    {'name': '12.88 元加电补贴', 'icon': '⚡', 'coin': '12'},
    {'name': '5幸运好礼积分', 'icon': '🪙', 'coin': '5'},
    {'name': '10幸运好礼积分', 'icon': '🪙', 'coin': '10'},
    {'name': '20幸运好礼积分', 'icon': '🪙', 'coin': '20'},
    {'name': '谢谢参与，明天再来', 'icon': '🍀', 'coin': '0'},
  ];

  static String get _today => DateTime.now().toString().substring(0, 10);
  static String get _yesterday => DateTime.now()
      .subtract(const Duration(days: 1))
      .toString()
      .substring(0, 10);

  final Random _random = Random();

  bool _loading = true;
  bool _hasScratchedToday = false;
  bool _settling = false;
  String _todayPrize = '';
  String _todayCoin = '5';
  int _streak = 0;
  String? _lastScratchDate;
  List<Map<String, dynamic>> _records = [];
  String _pendingPrize = '';
  String _pendingCoin = '5';
  double _progress = 0;
  bool _disposed = false;

  /// 中奖后由 view 展示奖品弹窗并 reveal 刮刮卡。
  VoidCallback? onPrizeWon;

  /// 重置后由 view 复位刮刮卡并提示。
  VoidCallback? onReset;

  bool get loading => _loading;
  bool get hasScratchedToday => _hasScratchedToday;
  String get todayPrize => _todayPrize;
  String get todayCoin => _todayCoin;
  int get streak => _streak;
  List<Map<String, dynamic>> get records => List.unmodifiable(_records);
  String get pendingCoin => _pendingCoin;
  double get progress => _progress;

  Future<void> initialize() => loadState();

  Future<void> loadState() async {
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

    final next = _pickPrize();
    _streak = prefs.getInt(_keyStreak) ?? 0;
    _lastScratchDate = lastDate;
    _records = records;
    _hasScratchedToday = hasScratched;
    _todayPrize = todayPrize;
    _todayCoin = todayCoin;
    _pendingPrize = next['name']!;
    _pendingCoin = next['coin']!;
    _loading = false;
    _notify();
  }

  /// 清除签到状态并重置刮刮卡。
  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLastDate);
    await prefs.remove(_keyStreak);
    await prefs.remove(_keyRecords);

    final next = _pickPrize();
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
    _notify();
    onReset?.call();
  }

  void onProgressChanged(double value) {
    if (_settling || _hasScratchedToday) return;
    _progress = value;
    _notify();

    if (value >= 45) {
      _settling = true;
      final newStreak = _lastScratchDate == _yesterday ? _streak + 1 : 1;
      _hasScratchedToday = true;
      _todayPrize = _pendingPrize;
      _todayCoin = _pendingCoin;
      _streak = newStreak;
      _progress = 100;
      _notify();
      onPrizeWon?.call();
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

    _records = records;
    _notify();
  }

  Map<String, String> _pickPrize() =>
      prizePool[_random.nextInt(prizePool.length)];

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
