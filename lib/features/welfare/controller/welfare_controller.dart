import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/utils/app_logger.dart';
import '../model/welfare_state.dart';
import '../model/welfare_task.dart';
import '../service/welfare_repository.dart';
import '../service/welfare_task_repository.dart';
import '../widget/welfare_prize_dialog.dart';
import '../widget/welfare_prize_preview.dart';
import '../widget/welfare_records_dialog.dart';
import '../widget/welfare_tip_bubble.dart';

/// 福利页 Controller：持有 State、调用 Repository、输出 ViewModel。
class WelfareController extends ChangeNotifier {
  WelfareController({
    WelfareRepository? repository,
    WelfareTaskRepository? taskRepository,
  }) : _repository = repository ?? WelfareRepository(),
       _taskRepository = taskRepository ?? WelfareTaskRepository() {
    initialize();
  }

  static const List<String> previewAmounts = [
    '25.88',
    '18.88',
    '15.88',
    '12.88',
  ];

  static String get _today => DateTime.now().toString().substring(0, 10);
  static String get _yesterday => DateTime.now()
      .subtract(const Duration(days: 1))
      .toString()
      .substring(0, 10);

  final WelfareRepository _repository;
  final WelfareTaskRepository _taskRepository;
  List<WelfareTask> _remoteTasks = const [];
  String? _loadedDate;
  bool _disposed = false;

  WelfareState _state = const WelfareState();
  WelfareState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ViewModel
  // ---------------------------------------------------------------------------

  WelfareTipBubbleData get tipData => WelfareTipBubbleData(
    streak: _state.streak,
    hasScratchedToday: _state.hasScratchedToday,
  );

  WelfarePrizePreviewData get prizePreviewData =>
      WelfarePrizePreviewData(amounts: previewAmounts);

  WelfarePrizeDialogData get prizeDialogData => WelfarePrizeDialogData(
    coin: _state.todayCoin,
    prize: _state.todayPrize,
    streak: _state.streak,
  );

  List<WelfareTask> get tasks => List.unmodifiable(_remoteTasks);

  List<String> get taskTitles =>
      _remoteTasks.map((task) => task.title).toList();

  List<WelfareRecordData> get recordRows => _state.records
      .map(
        (r) => WelfareRecordData(
          icon: r['icon'] as String? ?? '🎁',
          prize: r['prize'] as String? ?? '',
          date: r['date'] as String? ?? '',
          time: r['time'] as String? ?? '',
        ),
      )
      .toList();

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> initialize() async {
    await Future.wait([loadState(), _loadTasks()]);
  }

  Future<void> refreshIfDateChanged() async {
    if (_loadedDate == _today) return;
    await loadState();
    await _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await _taskRepository.fetchTasks();
      if (_disposed) return;
      _remoteTasks = tasks;
      notifyListeners();
    } catch (e) {
      AppLogger.error('WelfareTasks', '加载福利任务失败', e);
    }
  }

  Future<void> claimTask(WelfareTask task) async {
    if (task.claimed) return;
    try {
      final claimed = await _taskRepository.claimTask(task.id);
      AnalyticsService.instance.event(AnalyticsEvents.welfareClaim, {
        'task_id': task.id,
      });
      if (_disposed) return;
      _remoteTasks = [
        for (final current in _remoteTasks)
          current.id == claimed.id ? claimed : current,
      ];
      _state = _state.copyWith(notice: AppL10n.require.welfareTaskClaimed);
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.welfareTaskClaimFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  Future<void> loadState() async {
    try {
      final snapshot = await _repository.loadState();
      if (_disposed) return;
      _applyLoadedState(snapshot);
    } catch (e) {
      AppLogger.error('WelfareLoad', '加载签到数据失败', e);
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        actionError: AppL10n.require.welfareSaveRecordFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  void _applyLoadedState(WelfareSnapshot snapshot) {
    _loadedDate = _today;
    final hasScratched = snapshot.lastScratchDate == _today;
    String todayPrize = '';
    String todayCoin = '5';
    if (hasScratched) {
      for (final r in snapshot.records) {
        if (r['date'] == _today) {
          todayPrize = r['prize'] as String? ?? '';
          todayCoin = r['coin'] as String? ?? '5';
          break;
        }
      }
    }
    final next = _repository.pickPrize();

    _state = _state.copyWith(
      loading: false,
      streak: snapshot.streak,
      lastScratchDate: snapshot.lastScratchDate,
      records: snapshot.records,
      hasScratchedToday: hasScratched,
      todayPrize: todayPrize,
      todayCoin: todayCoin,
      pendingPrize: next['name']!,
      pendingIcon: next['icon']!,
      prizeIcon: hasScratched ? _state.prizeIcon : next['icon']!,
      pendingCoin: next['coin']!,
    );
    notifyListeners();
  }

  Future<void> resetAll() async {
    try {
      await _repository.resetAll();
      if (_disposed) return;
      final next = _repository.pickPrize();
      _state = WelfareState(
        loading: false,
        pendingPrize: next['name']!,
        pendingIcon: next['icon']!,
        pendingCoin: next['coin']!,
        resetRequested: true,
        notice: AppL10n.require.welfareResetSuccess,
      );
      notifyListeners();
    } catch (e) {
      AppLogger.error('WelfareReset', '重置签到数据失败', e);
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.welfareResetFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  void onProgressChanged(double value) {
    if (_state.settling || _state.hasScratchedToday) return;

    _state = _state.copyWith(progress: value);
    notifyListeners();
    if (value < _Constants.prizeThreshold) return;

    final newStreak = _state.lastScratchDate == _yesterday
        ? _state.streak + 1
        : 1;
    // 先标记为结算中防止重复刮卡，持久化成功后再提交中奖状态。
    _state = _state.copyWith(settling: true);
    notifyListeners();
    _persistRecord(newStreak);
  }

  Future<void> _persistRecord(int newStreak) async {
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final record = <String, dynamic>{
      'date': _today,
      'time': timeStr,
      'prize': _state.pendingPrize,
      'coin': _state.pendingCoin,
      'icon': _state.pendingIcon,
    };
    final records = [record, ..._state.records];

    try {
      await _repository.saveRecord(
        date: _today,
        streak: newStreak,
        records: records,
      );
      if (_disposed) return;
      _state = _state.copyWith(
        settling: false,
        hasScratchedToday: true,
        todayPrize: _state.pendingPrize,
        todayCoin: _state.pendingCoin,
        prizeIcon: _state.pendingIcon,
        streak: newStreak,
        progress: _Constants.maxProgress,
        prizeWon: true,
        records: records,
      );
      notifyListeners();
    } catch (e) {
      AppLogger.error('WelfarePersist', '保存签到记录失败', e);
      if (_disposed) return;
      // 持久化失败则回滚，允许重新刮卡，避免出现"看到中奖但重启后丢失"。
      _state = _state.copyWith(
        settling: false,
        progress: 0,
        actionError: AppL10n.require.welfareSaveRecordFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  void clearPrizeWon() => _state = _state.copyWith(prizeWon: false);
  void clearResetRequested() => _state = _state.copyWith(resetRequested: false);
  void clearNotice() => _state = _state.copyWith(clearNotice: true);
  void clearActionError() => _state = _state.copyWith(clearActionError: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

abstract class _Constants {
  static const double prizeThreshold = 45;
  static const double maxProgress = 100;
}
