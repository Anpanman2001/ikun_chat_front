import 'dart:math';

/// 左右算式比较关系（只比大小，不考虑相等）。
enum MathRelation { less, greater }

extension MathRelationX on MathRelation {
  String get symbol => switch (this) {
    MathRelation.less => '<',
    MathRelation.greater => '>',
  };

  static MathRelation fromComparison(int value) =>
      value < 0 ? MathRelation.less : MathRelation.greater;
}

/// 一道比大小题：只暴露算式，不暴露计算结果给 UI。
class MathQuestion {
  const MathQuestion({
    required this.leftExpression,
    required this.rightExpression,
    required this.relation,
  });

  final String leftExpression;
  final String rightExpression;
  final MathRelation relation;
}

/// 固定 100 道题库：确定性生成，平衡 < / > 两种关系（不出现相等），
/// 每次对局从中不重复随机抽 10 题。
class MathQuestionBank {
  MathQuestionBank({int seed = 20261226})
      : _bank = _generateBank(seed);

  static const int bankSize = 100;
  static const int questionsPerRound = 10;

  final List<MathQuestion> _bank;

  List<MathQuestion> get questions => List.unmodifiable(_bank);

  /// 随机抽取 [count] 道不重复的题。
  List<MathQuestion> pickRound({
    int count = questionsPerRound,
    Random? random,
  }) {
    final rng = random ?? Random();
    final pool = [..._bank]..shuffle(rng);
    return pool.take(min(count, pool.length)).toList();
  }

  static List<MathQuestion> _generateBank(int seed) {
    final rng = Random(seed);
    const cycle = [MathRelation.greater, MathRelation.less];
    return List.generate(bankSize, (index) {
      final target = cycle[index % cycle.length];
      final leftValue = 10 + rng.nextInt(50);
      final rightValue = switch (target) {
        MathRelation.greater =>
          (leftValue - (1 + rng.nextInt(12))).clamp(0, 999),
        MathRelation.less => leftValue + 1 + rng.nextInt(12),
      };
      final left = _expressionForValue(leftValue, rng);
      var right = _expressionForValue(rightValue, rng);
      var guard = 0;
      while (right == left && guard++ < 8) {
        right = _expressionForValue(rightValue, rng);
      }
      return MathQuestion(
        leftExpression: left,
        rightExpression: right,
        relation: MathRelationX.fromComparison(leftValue - rightValue),
      );
    });
  }

  /// 构造一条结果恰为 [value] 的两段式四则算式，如 `8 × 7 − 6`。
  static String _expressionForValue(int value, Random rng) {
    final mode = rng.nextInt(6);
    switch (mode) {
      case 0: // a + b
        final a = 1 + rng.nextInt((value - 1).clamp(1, 40));
        return '$a + ${value - a}';
      case 1: // a − b
        final b = 1 + rng.nextInt(20);
        return '${value + b} − $b';
      case 2: // a × b + c
        final a = 2 + rng.nextInt(8);
        final b = 2 + rng.nextInt(8);
        final c = value - a * b;
        if (c >= 0 && c <= 20) return '$a × $b + $c';
        break;
      case 3: // a × b − c
        final a = 2 + rng.nextInt(8);
        final b = 2 + rng.nextInt(8);
        final c = a * b - value;
        if (c > 0 && c <= 20) return '$a × $b − $c';
        break;
      case 4: // a ÷ b + c（整除）
        final b = 2 + rng.nextInt(7);
        final q = 2 + rng.nextInt(10);
        final c = value - q;
        if (c >= 0 && c <= 20) return '${b * q} ÷ $b + $c';
        break;
      case 5: // a + b − c
        final a = 5 + rng.nextInt(20);
        final b = 5 + rng.nextInt(20);
        final c = a + b - value;
        if (c > 0 && c <= 20) return '$a + $b − $c';
        break;
    }
    final a = 1 + rng.nextInt((value - 1).clamp(1, 40));
    return '$a + ${value - a}';
  }
}
