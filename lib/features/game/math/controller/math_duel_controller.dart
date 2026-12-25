import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../../core/analytics/analytics_events.dart';
import '../../../../core/analytics/analytics_service.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../service/game_repository.dart';
import '../model/math_duel_state.dart';
import '../model/math_question.dart';

/// 算术对决 Controller：持有对局状态、计时、AI 对手与成绩折算。
class MathDuelController extends ChangeNotifier {
  MathDuelController({
    MathQuestionBank? bank,
    GameRepository? repository,
    Random? random,
    Duration? tick,
    int? aiMinIntervalMs,
    int? aiMaxIntervalMs,
  })  : _bank = bank ?? MathQuestionBank(),
        _repository = repository ?? GameRepository(),
        _random = random ?? Random(),
        _tick = tick ?? const Duration(milliseconds: 100),
        _aiMinIntervalMs = aiMinIntervalMs ?? defaultAiMinIntervalMs,
        _aiMaxIntervalMs = aiMaxIntervalMs ?? defaultAiMaxIntervalMs {
    _loadBestScore();
  }

  static const int defaultAiMinIntervalMs = 1800;
  static const int defaultAiMaxIntervalMs = 3400;
  static const int feedbackDelayMs = 700;

  final MathQuestionBank _bank;
  final GameRepository _repository;
  final Random _random;
  final Duration _tick;
  final int _aiMinIntervalMs;
  final int _aiMaxIntervalMs;

  Timer? _timer;
  Timer? _feedbackTimer;
  List<MathQuestion> _queue = [];
  List<int> _aiSchedule = [];
  int _questionStartMs = 0;
  int _bestTimeMs = 0;
  bool _active = true;
  bool _suspended = false;
  bool _disposed = false;

  MathDuelState _state = const MathDuelState();
  MathDuelState get state => _state;

  int get bestTimeMs => _bestTimeMs;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> _loadBestScore() async {
    // 复用本地最高分存储键，避免与打地鼠成绩混淆：单独保存最快用时。
    final best = await _repository.loadBestTimeMs();
    if (_disposed) return;
    _bestTimeMs = best;
    notifyListeners();
  }

  /// 开始一局。
  ///
  /// [targetTimeMs] > 0 时为异步 PK（击败目标用时），否则为智能对手竞速。
  void start({
    MathDuelMode mode = MathDuelMode.aiRace,
    int targetTimeMs = 0,
    String targetNickname = '',
  }) {
    _stopTimers();
    _queue = _bank.pickRound(count: _bank.questions.length, random: _random);
    _aiSchedule = _buildAiSchedule();
    _questionStartMs = 0;

    _state = MathDuelState(
      mode: mode,
      playing: true,
      question: _nextQuestion(),
      questionNumber: 1,
      timeLeft: MathDuelState.secondsPerQuestion,
      aiTimeMs: _aiSchedule.last,
      targetTimeMs: targetTimeMs,
      targetNickname: targetNickname,
    );
    notifyListeners();

    AnalyticsService.instance.event(AnalyticsEvents.mathDuelStart, {
      'mode': mode == MathDuelMode.aiRace ? 'ai_race' : 'async_pk',
    });
    if (_active) _startTimer();
  }

  void setActive(bool active) {
    if (_disposed || active == _active) return;
    _active = active;
    if (!active) {
      if (!_state.playing) return;
      _suspended = true;
      _stopTimers();
      return;
    }
    if (!_suspended || !_state.playing) return;
    _suspended = false;
    if (_state.feedback == null) _startTimer();
    _scheduleFeedbackAdvance();
  }

  /// 提交手画识别结果；[null] 表示未识别。
  void submit(MathRelation? recognized) {
    final question = _state.question;
    if (!_state.playing || question == null || _state.feedback != null) return;

    _timer?.cancel();
    final correct = recognized == question.relation;
    _state = _state.copyWith(
      feedback: AnswerFeedback(
        recognized: recognized,
        expected: question.relation,
        correct: correct,
        timeout: false,
      ),
    );
    notifyListeners();

    if (correct) {
      final correctCount = _state.correctCount + 1;
      _state = _state.copyWith(correctCount: correctCount);
      notifyListeners();
      if (correctCount >= MathDuelState.totalCorrectRequired) {
        _finish(playerFinished: true);
        return;
      }
    }
    _scheduleFeedbackAdvance();
  }

  void _scheduleFeedbackAdvance() {
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(
      Duration(milliseconds: feedbackDelayMs),
      _advanceQuestion,
    );
  }

  void _advanceQuestion() {
    if (_disposed || !_state.playing || _state.feedback == null) return;
    final next = _nextQuestion();
    if (next == null) {
      _finish(playerFinished: false);
      return;
    }
    _questionStartMs = _state.elapsedMs;
    _state = _state.copyWith(
      question: next,
      questionNumber: _state.questionNumber + 1,
      timeLeft: MathDuelState.secondsPerQuestion,
      clearFeedback: true,
    );
    notifyListeners();
    if (_active) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    if (!_state.playing || _state.feedback != null) return;
    final elapsedMs = _state.elapsedMs + _tick.inMilliseconds;
    final spentOnQuestion = elapsedMs - _questionStartMs;
    final timeLeft = max(
      0,
      MathDuelState.secondsPerQuestion - (spentOnQuestion / 1000).ceil(),
    );

    final aiCorrect = _aiSchedule.where((t) => t <= elapsedMs).length;
    final aiFinished = aiCorrect >= MathDuelState.totalCorrectRequired;

    _state = _state.copyWith(
      elapsedMs: elapsedMs,
      timeLeft: timeLeft,
      aiCorrect: aiCorrect,
      aiTimeMs: aiFinished ? elapsedMs : _state.aiTimeMs,
    );

    if (aiFinished && _state.mode == MathDuelMode.aiRace) {
      _finish(playerFinished: false);
      return;
    }
    if (timeLeft <= 0) {
      _timer?.cancel();
      final question = _state.question;
      _state = _state.copyWith(
        feedback: AnswerFeedback(
          recognized: null,
          expected: question!.relation,
          correct: false,
          timeout: true,
        ),
      );
      notifyListeners();
      _scheduleFeedbackAdvance();
      return;
    }
    notifyListeners();
  }

  void _finish({required bool playerFinished}) {
    _stopTimers();
    // 只有答满 10 题才算完成：未完成时按「未完成」处理，不折算成绩、不上榜。
    final timeMs = playerFinished ? _state.elapsedMs : 0;
    final score = playerFinished ? scoreFromElapsedMs(timeMs) : 0;
    final won = switch (_state.mode) {
      MathDuelMode.aiRace =>
        playerFinished && _state.aiCorrect < MathDuelState.totalCorrectRequired,
      MathDuelMode.asyncPk =>
        playerFinished && _state.targetTimeMs > 0 && timeMs < _state.targetTimeMs,
    };

    _state = _state.copyWith(
      playing: false,
      finished: true,
      won: won,
      resultTimeMs: timeMs,
      resultScore: score,
      clearFeedback: true,
    );
    notifyListeners();

    AnalyticsService.instance.event(AnalyticsEvents.mathDuelFinish, {
      'mode': _state.mode == MathDuelMode.aiRace ? 'ai_race' : 'async_pk',
      'won': won,
      'completed': playerFinished,
      'correct': _state.correctCount,
      'time_ms': timeMs,
      'score': score,
    });

    if (!playerFinished) return;
    if (timeMs > 0 && (_bestTimeMs == 0 || timeMs < _bestTimeMs)) {
      _bestTimeMs = timeMs;
      unawaited(_repository.saveBestTimeMs(timeMs));
    }
    unawaited(submitScore());
  }

  Future<void> submitScore() async {
    if (_state.submitting || _state.resultScore <= 0) return;
    _state = _state.copyWith(submitting: true);
    notifyListeners();
    try {
      await _repository.submitScore(_state.resultScore);
      if (_disposed) return;
      _state = _state.copyWith(
        submitting: false,
        notice: AppL10n.require.gameSubmitSuccess,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('提交算术对决成绩失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        submitting: false,
        actionError: AppL10n.require.gameSubmitFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  void clearNotice() => _state = _state.copyWith(clearNotice: true);
  void clearActionError() => _state = _state.copyWith(clearActionError: true);

  /// 用时（毫秒）折算为榜单分数：21.8s → 78,200 分。
  static int scoreFromElapsedMs(int ms) => (100000 - ms).clamp(0, 100000);

  /// 榜单分数反推用时（毫秒）。
  static int elapsedMsFromScore(int score) => (100000 - score).clamp(0, 100000);

  MathQuestion? _nextQuestion() =>
      _queue.isEmpty ? null : _queue.removeAt(0);

  List<int> _buildAiSchedule() {
    var total = 0;
    final span = (_aiMaxIntervalMs - _aiMinIntervalMs).clamp(1, 1 << 30);
    return List.generate(MathDuelState.totalCorrectRequired, (_) {
      total += _aiMinIntervalMs + _random.nextInt(span);
      return total;
    });
  }

  void _stopTimers() {
    _timer?.cancel();
    _feedbackTimer?.cancel();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopTimers();
    super.dispose();
  }
}
