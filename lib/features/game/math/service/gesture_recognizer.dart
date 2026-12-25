import 'dart:ui' show Offset;

import '../model/math_question.dart';

/// 手画 `>` `<` 识别器（纯几何，无外部依赖，便于单测）。
///
/// 判定依据：`>` 的首尾两端都在左侧、折点明显偏右；`<` 相反。
/// 支持一笔画与两笔画，`=` 及无尖角轨迹返回 null。
class GestureRecognizer {
  const GestureRecognizer._();

  static const double minWidth = 24;
  static const double minHeight = 6;
  static const double apexRatio = 0.25;

  static MathRelation? recognize(List<List<Offset>> strokes) {
    final points = strokes.expand((s) => s).toList();
    if (points.length < 4) return null;

    var minX = points.first.dx;
    var maxX = minX;
    var minY = points.first.dy;
    var maxY = minY;
    for (final p in points) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
    final width = maxX - minX;
    final height = maxY - minY;
    if (width < minWidth || height < minHeight) return null;

    // 首尾横向位置：一笔尖角或两笔尖角的起止点都落在开口一侧。
    final startX = points.first.dx - minX;
    final endX = points.last.dx - minX;
    final threshold = width * apexRatio;

    // 尖角朝右：首尾明显在左，最右点明显比两端靠右。
    if (maxX - minX - startX > threshold &&
        maxX - minX - endX > threshold) {
      return MathRelation.greater;
    }
    // 尖角朝左：首尾明显在右，最左点明显比两端靠左。
    if (startX > threshold && endX > threshold) {
      return MathRelation.less;
    }
    return null;
  }
}
