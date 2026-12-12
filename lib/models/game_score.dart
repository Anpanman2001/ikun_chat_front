import 'package:freezed_annotation/freezed_annotation.dart';

part 'game_score.freezed.dart';
part 'game_score.g.dart';

String _stringFromJson(dynamic value) => value?.toString() ?? '';
int _intFromJson(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

/// 游戏排行榜条目
@freezed
abstract class GameScore with _$GameScore {
  const GameScore._();

  const factory GameScore({
    @JsonKey(fromJson: _intFromJson) required int rank,
    @JsonKey(name: 'user_id', fromJson: _stringFromJson) required String userId,
    required String nickname,
    @JsonKey(fromJson: _intFromJson) required int score,
  }) = _GameScore;

  factory GameScore.fromJson(Map<String, dynamic> json) =>
      _$GameScoreFromJson(json);

  bool get isFirst => rank == 1;

  bool get isSecond => rank == 2;

  bool get isThird => rank == 3;

  /// 奖牌 emoji
  String get medalEmoji {
    if (isFirst) return '🥇';
    if (isSecond) return '🥈';
    if (isThird) return '🥉';
    return '$rank';
  }
}
