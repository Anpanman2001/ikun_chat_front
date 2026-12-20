import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/localization/app_l10n.dart';
import '../model/game_state.dart';
import '../service/game_audio.dart';
import '../service/game_repository.dart';
import '../widget/game_cell.dart';
import '../widget/game_header.dart';

/// 游戏页 Controller：持有 State、调用 Repository、输出 ViewModel。
class GameController extends ChangeNotifier {
  GameController({GameRepository? repository})
    : _repository = repository ?? GameRepository() {
    _loadBestScore();
  }

  static const int totalTime = 60;
  static const int holeCount = 9;
  static const int pointsPerHit = 10;

  static const String _bgmAsset = 'assets/music/ikunmusic.mp3';

  final GameRepository _repository;
  final Random _random = Random();

  Timer? _timer;
  Timer? _moleTimer;
  Timer? _popupTimer;
  Timer? _comboTimer;
  int _combo = 0;
  int _moleVisibleMs = 800;
  int _moleIntervalMs = 1500;
  bool _bgmPlaying = false;
  bool _submitting = false;
  bool _active = true;
  bool _gameSuspended = false;
  bool _disposed = false;

  GameState _state = const GameState();
  GameState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ViewModel
  // ---------------------------------------------------------------------------

  GameHeaderData get headerData => GameHeaderData(
    score: _state.score,
    timeLeft: _state.timeLeft,
    totalTime: totalTime,
    playing: _state.playing,
  );

  List<GameCellData> get cells => [
    for (var i = 0; i < holeCount; i++)
      GameCellData(index: i, state: _state.moleStates[i]),
  ];

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _loadBestScore() async {
    final best = await _repository.loadBestScore();
    if (_disposed) return;
    _state = _state.copyWith(bestScore: best);
    notifyListeners();
  }

  void startGame() {
    AnalyticsService.instance.event(AnalyticsEvents.gameStart);
    _combo = 0;
    _moleVisibleMs = 800;
    _moleIntervalMs = 1500;
    _state = GameState(bestScore: _state.bestScore, playing: true);
    notifyListeners();

    _playBgm();
    _startCountdown();
    _scheduleMole();
  }

  void setActive(bool active) {
    if (_disposed || active == _active) return;
    _active = active;
    if (!active) {
      if (!_state.playing) return;
      _gameSuspended = true;
      _timer?.cancel();
      _moleTimer?.cancel();
      _popupTimer?.cancel();
      _comboTimer?.cancel();
      _stopBgm();
      return;
    }
    if (!_gameSuspended || !_state.playing) return;
    _gameSuspended = false;
    _startCountdown();
    _scheduleMole();
    _playBgm();
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_state.playing) return;
      final timeLeft = _state.timeLeft - 1;
      if (timeLeft <= 0) {
        _endGame();
      } else {
        _state = _state.copyWith(timeLeft: timeLeft);
        notifyListeners();
      }
    });
  }

  void whack(int hole) {
    if (!_state.playing || _state.moleStates[hole] != 2) return;

    _combo++;
    final points =
        pointsPerHit *
        (_combo >= 10
            ? 3
            : _combo >= 5
            ? 2
            : 1);
    final moleStates = [..._state.moleStates]..[hole] = 3;
    var comboDisplay = _state.comboDisplay;

    if (_combo >= 3) {
      comboDisplay = _combo;
      _comboTimer?.cancel();
      _comboTimer = Timer(const Duration(seconds: 1), () {
        if (_disposed) return;
        _combo = 0;
        _state = _state.copyWith(comboDisplay: 0);
        notifyListeners();
      });
    }

    _popupTimer?.cancel();
    _popupTimer = Timer(const Duration(milliseconds: 600), () {
      if (_disposed) return;
      _state = _state.copyWith(popupScore: 0);
      notifyListeners();
    });

    var interval = _moleIntervalMs;
    var visible = _moleVisibleMs;
    final oldScore = _state.score;
    final score = oldScore + points;
    if (oldScore ~/ 50 != score ~/ 50) {
      interval = max(500, interval - 100);
      visible = max(400, visible - 50);
    }
    _moleIntervalMs = interval;
    _moleVisibleMs = visible;

    _state = _state.copyWith(
      moleStates: moleStates,
      score: score,
      comboDisplay: comboDisplay,
      popupScore: points,
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_disposed || _state.moleStates[hole] != 3) return;
      final states = [..._state.moleStates]..[hole] = 0;
      _state = _state.copyWith(moleStates: states);
      notifyListeners();
    });
  }

  Future<void> submitScore() async {
    if (_submitting) return;
    _submitting = true;
    try {
      await _repository.submitScore(_state.score);
      AnalyticsService.instance.event(AnalyticsEvents.gameScoreSubmit, {
        'score': _state.score,
      });
      if (_disposed) return;
      _state = _state.copyWith(notice: AppL10n.require.gameSubmitSuccess);
      notifyListeners();
    } catch (e) {
      debugPrint('提交分数失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.gameSubmitFailedDetail('$e'),
      );
      notifyListeners();
    } finally {
      _submitting = false;
    }
  }

  void clearGameOver() => _state = _state.copyWith(gameOver: false);
  void clearNotice() => _state = _state.copyWith(clearNotice: true);
  void clearActionError() => _state = _state.copyWith(clearActionError: true);

  // ---------------------------------------------------------------------------
  // Internals
  // ---------------------------------------------------------------------------

  void _playBgm() {
    if (_bgmPlaying) return;
    GameAudio.play(_bgmAsset);
    _bgmPlaying = true;
  }

  void _stopBgm() {
    if (!_bgmPlaying) return;
    GameAudio.stop();
    _bgmPlaying = false;
  }

  void _scheduleMole() {
    if (!_state.playing) return;
    _moleTimer?.cancel();
    _moleTimer = Timer(Duration(milliseconds: _moleIntervalMs), _popMole);
  }

  void _popMole() {
    if (!_state.playing) return;

    final emptyHoles = <int>[];
    for (var i = 0; i < holeCount; i++) {
      if (_state.moleStates[i] == 0) emptyHoles.add(i);
    }
    if (emptyHoles.isEmpty) {
      _scheduleMole();
      return;
    }

    final hole = emptyHoles[_random.nextInt(emptyHoles.length)];
    _setMoleState(hole, 1);

    Future.delayed(const Duration(milliseconds: 200), () {
      if (_disposed || !_state.playing || _state.moleStates[hole] != 1) return;
      _setMoleState(hole, 2);
    });

    _moleTimer = Timer(Duration(milliseconds: _moleVisibleMs), () {
      if (_disposed || !_state.playing) return;
      if (_state.moleStates[hole] == 2 || _state.moleStates[hole] == 1) {
        _setMoleState(hole, 4);
        _combo = 0;
        Future.delayed(const Duration(milliseconds: 200), () {
          if (_disposed || _state.moleStates[hole] != 4) return;
          _setMoleState(hole, 0);
        });
      }
      _scheduleMole();
    });
  }

  void _setMoleState(int hole, int state) {
    final moleStates = [..._state.moleStates]..[hole] = state;
    _state = _state.copyWith(moleStates: moleStates);
    notifyListeners();
  }

  void _endGame() {
    _gameSuspended = false;
    _timer?.cancel();
    _moleTimer?.cancel();
    _stopBgm();
    var bestScore = _state.bestScore;
    if (_state.score > bestScore) {
      bestScore = _state.score;
      unawaited(_repository.saveBestScore(bestScore));
    }
    _state = _state.copyWith(
      playing: false,
      bestScore: bestScore,
      gameOver: true,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _moleTimer?.cancel();
    _popupTimer?.cancel();
    _comboTimer?.cancel();
    _stopBgm();
    super.dispose();
  }
}
