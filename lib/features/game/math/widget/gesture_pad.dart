import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../uikit/theme/app_color_set.dart';
import '../../../../uikit/theme/app_theme_scope.dart';
import '../model/math_question.dart';
import '../service/gesture_recognizer.dart';

/// 手画手势画板：采集一笔或多笔轨迹，抬手后回调识别关系。
class GesturePad extends StatefulWidget {
  const GesturePad({
    super.key,
    required this.onRecognized,
    this.enabled = true,
    this.height = 164,
    this.strokeColor,
    this.hint,
  });

  final ValueChanged<MathRelation?> onRecognized;
  final bool enabled;
  final double height;
  final Color? strokeColor;
  final String? hint;

  @override
  State<GesturePad> createState() => _GesturePadState();
}

class _GesturePadState extends State<GesturePad> {
  static const Duration _strokeGap = Duration(milliseconds: 220);

  final List<List<Offset>> _strokes = [];
  List<Offset>? _active;
  Timer? _commitTimer;

  @override
  void dispose() {
    _commitTimer?.cancel();
    super.dispose();
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _active = null;
    });
  }

  void _finishStroke() {
    final current = _active;
    if (current == null || current.isEmpty) return;
    setState(() {
      _strokes.add(current);
      _active = null;
    });
    // 等待短暂间隔，允许 "=" 两横或折线分两笔书写后再统一识别。
    _commitTimer?.cancel();
    _commitTimer = Timer(_strokeGap, _commit);
  }

  void _commit() {
    if (_strokes.isEmpty) return;
    final relation = GestureRecognizer.recognize(_strokes);
    _clear();
    widget.onRecognized(relation);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.strokeColor ?? context.appColor(AppColorSet.fillPrimary);
    final borderColor = context.appColor(AppColorSet.border);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: widget.enabled
          ? (d) {
              _commitTimer?.cancel();
              setState(() {
                _active = [d.localPosition];
              });
            }
          : null,
      onPanUpdate: widget.enabled
          ? (d) {
              final active = _active;
              if (active == null) return;
              setState(() => active.add(d.localPosition));
            }
          : null,
      onPanEnd: widget.enabled ? (_) => _finishStroke() : null,
      onPanCancel: widget.enabled ? () => setState(() => _active = null) : null,
      child: CustomPaint(
        painter: _StrokePainter(
          strokes: [..._strokes, if (_active != null) _active!],
          color: color,
          borderColor: borderColor,
          hint: widget.hint,
          hintColor: context.appColor(AppColorSet.textTertiary),
        ),
        child: SizedBox(width: double.infinity, height: widget.height),
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  const _StrokePainter({
    required this.strokes,
    required this.color,
    required this.borderColor,
    required this.hint,
    required this.hintColor,
  });

  final List<List<Offset>> strokes;
  final Color color;
  final Color borderColor;
  final String? hint;
  final Color hintColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 2.5, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (var i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    if (strokes.isEmpty && hint != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: hint,
          style: TextStyle(color: hintColor, fontSize: 13),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width - 32);
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter old) =>
      old.strokes != strokes || old.color != color || old.hint != hint;
}
