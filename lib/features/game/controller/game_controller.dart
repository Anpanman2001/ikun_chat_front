import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../chat/service/chat_service.dart';
import '../service/game_audio.dart';

/// 打地鼠游戏状态与规则：计时、地鼠状态、连击、得分与成绩提交。
class GameController extends ChangeNotifier {
  GameController() {
    _loadBestScore();
  }

  static const int totalTime = 60;
  static const int holeCount = 9;
  static const int pointsPerHit = 10;

  static const String _bestScoreKey = 'game_best_score';
  static const String _bgmAsset = 'assets/music/ikunmusic.mp3';

  // 0=空, 1=冒出中, 2=等待被敲, 3=被打中, 4=缩回中
  final List<int> _moleStates = List.filled(holeCount, 0);
  final Random _random = Random();

  Timer? _timer;
  Timer? _moleTimer;
  Timer? _popupTimer;
  Timer? _comboTimer;

  bool _playing = false;
  int _score = 0;
  int _timeLeft = totalTime;
  int _bestScore = 0;
  int _moleVisibleMs = 800;
  int _moleIntervalMs = 1500;
  int _popupScore = 0;
  int _combo = 0;
  int _comboDisplay = 0;
  bool _bgmPlaying = false;
  bool _disposed = false;

  /// 由 view 注入，controller 不依赖 BuildContext。
  void Function(String message)? onNotice;
  void Function(String message)? onError;
  VoidCallback? onGameOver;

  List<int> get moleStates => List.unmodifiable(_moleStates);
  bool get playing => _playing;
  int get score => _score;
  int get timeLeft => _timeLeft;
  int get bestScore => _bestScore;
  int get popupScore => _popupScore;
  int get comboDisplay => _comboDisplay;

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (_disposed) return;
    _bestScore = prefs.getInt(_bestScoreKey) ?? 0;
    _notify();
  }

  Future<void> _saveBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bestScoreKey, _bestScore);
  }

  void startGame() {
    _playing = true;
    _score = 0;
    _timeLeft = totalTime;
    _moleVisibleMs = 800;
    _moleIntervalMs = 1500;
    _combo = 0;
    for (var i = 0; i < holeCount; i++) {
      _moleStates[i] = 0;
    }
    _notify();

    _playBgm();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_playing) return;
      _timeLeft--;
      if (_timeLeft <= 0) {
        _endGame();
      } else {
        _notify();
      }
    });

    _scheduleMole();
  }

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
    if (!_playing) return;
    _moleTimer?.cancel();
    _moleTimer = Timer(Duration(milliseconds: _moleIntervalMs), _popMole);
  }

  void _popMole() {
    if (!_playing) return;

    final emptyHoles = <int>[];
    for (var i = 0; i < holeCount; i++) {
      if (_moleStates[i] == 0) emptyHoles.add(i);
    }
    if (emptyHoles.isEmpty) {
      _scheduleMole();
      return;
    }

    final hole = emptyHoles[_random.nextInt(emptyHoles.length)];
    _moleStates[hole] = 1;
    _notify();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (_disposed || !_playing || _moleStates[hole] != 1) return;
      _moleStates[hole] = 2;
      _notify();
    });

    _moleTimer = Timer(Duration(milliseconds: _moleVisibleMs), () {
      if (_disposed || !_playing) return;
      if (_moleStates[hole] == 2 || _moleStates[hole] == 1) {
        _moleStates[hole] = 4;
        _combo = 0;
        Future.delayed(const Duration(milliseconds: 200), () {
          if (_disposed || _moleStates[hole] != 4) return;
          _moleStates[hole] = 0;
          _notify();
        });
      }
      _notify();
      _scheduleMole();
    });
  }

  void whack(int hole) {
    if (!_playing || _moleStates[hole] != 2) return;

    _combo++;
    final points =
        pointsPerHit *
        (_combo >= 10 ? 3 : _combo >= 5 ? 2 : 1);

    _moleStates[hole] = 3;
    _score += points;

    if (_combo >= 3) {
      _comboDisplay = _combo;
      _comboTimer?.cancel();
      _comboTimer = Timer(const Duration(seconds: 1), () {
        if (_disposed) return;
        _comboDisplay = 0;
        _notify();
      });
    }

    _popupScore = points;
    _popupTimer?.cancel();
    _popupTimer = Timer(const Duration(milliseconds: 600), () {
      if (_disposed) return;
      _popupScore = 0;
      _notify();
    });

    if (_score % 50 == 0) {
      _moleIntervalMs = max(500, _moleIntervalMs - 100);
      _moleVisibleMs = max(400, _moleVisibleMs - 50);
    }
    _notify();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_disposed || _moleStates[hole] != 3) return;
      _moleStates[hole] = 0;
      _notify();
    });
  }

  void _endGame() {
    _timer?.cancel();
    _moleTimer?.cancel();
    _stopBgm();
    _playing = false;
    _notify();

    if (_score > _bestScore) {
      _bestScore = _score;
      _saveBestScore();
    }
    onGameOver?.call();
  }

  Future<void> submitScore() async {
    try {
      await ChatService.submitScore(_score);
      onNotice?.call('分数提交成功！');
    } catch (e) {
      onError?.call('提交失败: $e');
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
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
