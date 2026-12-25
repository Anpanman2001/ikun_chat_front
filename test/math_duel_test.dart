import 'dart:math';

import 'package:chatfront/features/game/math/controller/math_duel_controller.dart';
import 'package:chatfront/features/game/math/model/math_duel_state.dart';
import 'package:chatfront/features/game/math/model/math_question.dart';
import 'package:chatfront/features/game/math/service/gesture_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('MathQuestionBank', () {
    test('题库固定 100 题且只有 < / > 两种关系、分布均衡', () {
      final bank = MathQuestionBank();
      expect(bank.questions.length, 100);
      final counts = <MathRelation, int>{
        MathRelation.less: 0,
        MathRelation.greater: 0,
      };
      for (final q in bank.questions) {
        counts[q.relation] = counts[q.relation]! + 1;
      }
      expect(counts[MathRelation.less], greaterThan(40));
      expect(counts[MathRelation.greater], greaterThan(40));
    });

    test('题库不出现左右相等', () {
      final bank = MathQuestionBank();
      for (final q in bank.questions) {
        expect(_eval(q.leftExpression), isNot(_eval(q.rightExpression)));
      }
    });

    test('每道算式结果正确且关系与数值一致', () {
      final bank = MathQuestionBank();
      for (final q in bank.questions) {
        final left = _eval(q.leftExpression);
        final right = _eval(q.rightExpression);
        expect(left, isNotNull, reason: '左侧算式无法解析: ${q.leftExpression}');
        expect(right, isNotNull, reason: '右侧算式无法解析: ${q.rightExpression}');
        expect(
          MathRelationX.fromComparison(left! - right!),
          q.relation,
          reason: '${q.leftExpression} vs ${q.rightExpression}',
        );
      }
    });

    test('每局抽取 10 题不重复', () {
      final bank = MathQuestionBank();
      final round = bank.pickRound(random: Random(7));
      expect(round.length, 10);
      final keys = round.map((q) => '${q.leftExpression}|${q.rightExpression}');
      expect(keys.toSet().length, 10);
    });
  });

  group('GestureRecognizer', () {
    test('识别 ">" 尖角朝右', () {
      const stroke = [
        Offset(0, 0),
        Offset(30, 30),
        Offset(60, 60),
        Offset(30, 90),
        Offset(0, 120),
      ];
      expect(GestureRecognizer.recognize([stroke]), MathRelation.greater);
    });

    test('识别 "<" 尖角朝左', () {
      const stroke = [
        Offset(60, 0),
        Offset(30, 30),
        Offset(0, 60),
        Offset(30, 90),
        Offset(60, 120),
      ];
      expect(GestureRecognizer.recognize([stroke]), MathRelation.less);
    });

    test('两横不识别为任何关系（已禁用等号）', () {
      const top = [Offset(0, 20), Offset(30, 20), Offset(60, 20)];
      const bottom = [Offset(0, 55), Offset(30, 55), Offset(60, 55)];
      expect(GestureRecognizer.recognize([top, bottom]), isNull);
    });

    test('过短或模糊轨迹返回 null', () {
      expect(GestureRecognizer.recognize([const [Offset(0, 0)]]), isNull);
      expect(
        GestureRecognizer.recognize([
          const [Offset(0, 0), Offset(5, 5), Offset(10, 10), Offset(15, 15)],
        ]),
        isNull,
      );
    });
  });

  group('MathDuelController', () {
    test('连续答对 10 题结束并折算成绩、判定获胜', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = MathDuelController(
        random: Random(3),
        tick: const Duration(milliseconds: 100),
      );
      addTearDown(controller.dispose);
      controller.start(
        mode: MathDuelMode.asyncPk,
        targetTimeMs: 60000,
        targetNickname: '测试对手',
      );

      for (var i = 0; i < 10; i++) {
        final q = controller.state.question!;
        controller.submit(q.relation);
        if (i < 9) {
          await Future<void>.delayed(
            const Duration(milliseconds: MathDuelController.feedbackDelayMs + 50),
          );
        }
      }

      expect(controller.state.finished, isTrue);
      expect(controller.state.correctCount, 10);
      expect(controller.state.won, isTrue);
      expect(controller.state.resultScore, greaterThan(0));
    });

    test('答错自动换题且不计入正确数', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = MathDuelController(
        random: Random(5),
        tick: const Duration(milliseconds: 100),
      );
      addTearDown(controller.dispose);
      controller.start();

      final q = controller.state.question!;
      final wrong = q.relation == MathRelation.greater
          ? MathRelation.less
          : MathRelation.greater;
      controller.submit(wrong);
      expect(controller.state.correctCount, 0);
      expect(controller.state.feedback?.correct, isFalse);
      expect(controller.state.feedback?.timeout, isFalse);

      await Future<void>.delayed(
        const Duration(milliseconds: MathDuelController.feedbackDelayMs + 50),
      );
      expect(controller.state.feedback, isNull);
      expect(controller.state.question, isNotNull);
    });

    test('AI 先完成时判为未完成，不折算成绩也不提交榜单', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = MathDuelController(
        random: Random(9),
        tick: const Duration(milliseconds: 20),
        aiMinIntervalMs: 40,
        aiMaxIntervalMs: 60,
      );
      addTearDown(controller.dispose);
      controller.start(mode: MathDuelMode.aiRace);

      // 一直不作答，等 AI 先完成 10 题。
      for (var i = 0; i < 100 && !controller.state.finished; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      expect(controller.state.finished, isTrue);
      expect(controller.state.won, isFalse);
      expect(controller.state.correctCount, lessThan(10));
      expect(controller.state.resultScore, 0);
      expect(controller.state.resultTimeMs, 0);
    });

    test('用时折算成绩公式', () {
      expect(MathDuelController.scoreFromElapsedMs(21800), 78200);
      expect(MathDuelController.elapsedMsFromScore(78200), 21800);
      expect(MathDuelController.scoreFromElapsedMs(200000), 0);
    });
  });
}

/// 解析 "a op b" 或 "a op b op c" 形式的整数算式（与题库生成规则一致）。
int? _eval(String expression) {
  final parts = expression.split(' ');
  if (parts.length != 3 && parts.length != 5) return null;
  int? apply(int x, String op, int y) => switch (op) {
    '+' => x + y,
    '−' => x - y,
    '×' => x * y,
    '÷' => y == 0 || x % y != 0 ? null : x ~/ y,
    _ => null,
  };
  final a = int.tryParse(parts[0]);
  final b = int.tryParse(parts[2]);
  if (a == null || b == null) return null;
  final first = apply(a, parts[1], b);
  if (first == null) return null;
  if (parts.length == 3) return first;
  final c = int.tryParse(parts[4]);
  if (c == null) return null;
  return apply(first, parts[3], c);
}
