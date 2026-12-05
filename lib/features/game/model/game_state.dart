/// 游戏页完整状态。
class GameState {
  const GameState({
    this.playing = false,
    this.score = 0,
    this.timeLeft = 60,
    this.bestScore = 0,
    this.moleStates = const [0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.popupScore = 0,
    this.comboDisplay = 0,
    this.settling = false,
    this.gameOver = false,
    this.notice,
    this.actionError,
  });

  final bool playing;
  final int score;
  final int timeLeft;
  final int bestScore;

  /// 0=空, 1=冒出中, 2=等待被敲, 3=被打中, 4=缩回中
  final List<int> moleStates;
  final int popupScore;
  final int comboDisplay;
  final bool settling;
  final bool gameOver;
  final String? notice;
  final String? actionError;

  GameState copyWith({
    bool? playing,
    int? score,
    int? timeLeft,
    int? bestScore,
    List<int>? moleStates,
    int? popupScore,
    int? comboDisplay,
    bool? settling,
    bool? gameOver,
    String? notice,
    String? actionError,
    bool clearNotice = false,
    bool clearActionError = false,
  }) {
    return GameState(
      playing: playing ?? this.playing,
      score: score ?? this.score,
      timeLeft: timeLeft ?? this.timeLeft,
      bestScore: bestScore ?? this.bestScore,
      moleStates: moleStates ?? this.moleStates,
      popupScore: popupScore ?? this.popupScore,
      comboDisplay: comboDisplay ?? this.comboDisplay,
      settling: settling ?? this.settling,
      gameOver: gameOver ?? this.gameOver,
      notice: clearNotice ? null : (notice ?? this.notice),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
