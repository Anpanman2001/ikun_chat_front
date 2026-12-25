import 'math_question.dart';

/// 算术对决对战模式。
enum MathDuelMode { aiRace, asyncPk }

/// 单题作答反馈。
class AnswerFeedback {
  const AnswerFeedback({
    required this.recognized,
    required this.expected,
    required this.correct,
    required this.timeout,
  });

  final MathRelation? recognized;
  final MathRelation expected;
  final bool correct;
  final bool timeout;
}

/// 算术对决完整状态。
class MathDuelState {
  const MathDuelState({
    this.mode = MathDuelMode.aiRace,
    this.playing = false,
    this.finished = false,
    this.question,
    this.questionNumber = 1,
    this.correctCount = 0,
    this.timeLeft = 10,
    this.elapsedMs = 0,
    this.aiCorrect = 0,
    this.aiTimeMs = 0,
    this.targetTimeMs = 0,
    this.targetNickname = '',
    this.won = false,
    this.resultTimeMs = 0,
    this.resultScore = 0,
    this.feedback,
    this.submitting = false,
    this.notice,
    this.actionError,
  });

  static const int totalCorrectRequired = 10;
  static const int secondsPerQuestion = 10;

  final MathDuelMode mode;
  final bool playing;
  final bool finished;
  final MathQuestion? question;
  final int questionNumber;
  final int correctCount;
  final int timeLeft;
  final int elapsedMs;
  final int aiCorrect;
  final int aiTimeMs;
  final int targetTimeMs;
  final String targetNickname;
  final bool won;
  final int resultTimeMs;
  final int resultScore;
  final AnswerFeedback? feedback;
  final bool submitting;
  final String? notice;
  final String? actionError;

  MathDuelState copyWith({
    MathDuelMode? mode,
    bool? playing,
    bool? finished,
    MathQuestion? question,
    int? questionNumber,
    int? correctCount,
    int? timeLeft,
    int? elapsedMs,
    int? aiCorrect,
    int? aiTimeMs,
    int? targetTimeMs,
    String? targetNickname,
    bool? won,
    int? resultTimeMs,
    int? resultScore,
    AnswerFeedback? feedback,
    bool clearFeedback = false,
    bool? submitting,
    String? notice,
    String? actionError,
    bool clearNotice = false,
    bool clearActionError = false,
  }) {
    return MathDuelState(
      mode: mode ?? this.mode,
      playing: playing ?? this.playing,
      finished: finished ?? this.finished,
      question: question ?? this.question,
      questionNumber: questionNumber ?? this.questionNumber,
      correctCount: correctCount ?? this.correctCount,
      timeLeft: timeLeft ?? this.timeLeft,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      aiCorrect: aiCorrect ?? this.aiCorrect,
      aiTimeMs: aiTimeMs ?? this.aiTimeMs,
      targetTimeMs: targetTimeMs ?? this.targetTimeMs,
      targetNickname: targetNickname ?? this.targetNickname,
      won: won ?? this.won,
      resultTimeMs: resultTimeMs ?? this.resultTimeMs,
      resultScore: resultScore ?? this.resultScore,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      submitting: submitting ?? this.submitting,
      notice: clearNotice ? null : (notice ?? this.notice),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }
}
