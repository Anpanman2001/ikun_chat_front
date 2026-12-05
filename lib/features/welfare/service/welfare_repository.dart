import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/app_l10n.dart';

/// 本地签到数据快照，由 Repository 返回给 Controller。
class WelfareSnapshot {
  const WelfareSnapshot({
    required this.lastScratchDate,
    required this.streak,
    required this.records,
  });

  final String? lastScratchDate;
  final int streak;
  final List<Map<String, dynamic>> records;
}

/// 福利页数据入口：本地签到状态持久化与奖品池。
class WelfareRepository {
  WelfareRepository({Future<SharedPreferences> Function()? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance;

  static const String lastDateKey = 'welfare_last_scratch_date';
  static const String streakKey = 'welfare_streak';
  static const String recordsKey = 'welfare_records';

  List<Map<String, String>> get prizePool {
    final l10n = AppL10n.require;
    return [
      {
        'name': l10n.welfarePrizeSubsidy('25.88'),
        'icon': '⚡',
        'coin': '25',
      },
      {
        'name': l10n.welfarePrizeSubsidy('18.88'),
        'icon': '⚡',
        'coin': '18',
      },
      {
        'name': l10n.welfarePrizeSubsidy('15.88'),
        'icon': '⚡',
        'coin': '15',
      },
      {
        'name': l10n.welfarePrizeSubsidy('12.88'),
        'icon': '⚡',
        'coin': '12',
      },
      {
        'name': l10n.welfarePrizePoints('5'),
        'icon': '🪙',
        'coin': '5',
      },
      {
        'name': l10n.welfarePrizePoints('10'),
        'icon': '🪙',
        'coin': '10',
      },
      {
        'name': l10n.welfarePrizePoints('20'),
        'icon': '🪙',
        'coin': '20',
      },
      {'name': l10n.welfarePrizeTryAgain, 'icon': '🍀', 'coin': '0'},
    ];
  }

  final Future<SharedPreferences> Function() _preferences;
  final Random _random = Random();

  Future<WelfareSnapshot> loadState() async {
    final prefs = await _preferences();
    final recordsJson = prefs.getString(recordsKey) ?? '[]';
    List<Map<String, dynamic>> records = [];
    try {
      records = (jsonDecode(recordsJson) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {}

    return WelfareSnapshot(
      lastScratchDate: prefs.getString(lastDateKey),
      streak: prefs.getInt(streakKey) ?? 0,
      records: records,
    );
  }

  Future<void> saveRecord({
    required String date,
    required int streak,
    required List<Map<String, dynamic>> records,
  }) async {
    final prefs = await _preferences();
    await prefs.setString(lastDateKey, date);
    await prefs.setInt(streakKey, streak);
    await prefs.setString(recordsKey, jsonEncode(records));
  }

  Future<void> resetAll() async {
    final prefs = await _preferences();
    await prefs.remove(lastDateKey);
    await prefs.remove(streakKey);
    await prefs.remove(recordsKey);
  }

  Map<String, String> pickPrize() =>
      prizePool[_random.nextInt(prizePool.length)];
}
