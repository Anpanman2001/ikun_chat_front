// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_score.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GameScore _$GameScoreFromJson(Map<String, dynamic> json) => _GameScore(
  rank: _intFromJson(json['rank']),
  userId: _stringFromJson(json['user_id']),
  nickname: json['nickname'] as String,
  score: _intFromJson(json['score']),
);

Map<String, dynamic> _$GameScoreToJson(_GameScore instance) =>
    <String, dynamic>{
      'rank': instance.rank,
      'user_id': instance.userId,
      'nickname': instance.nickname,
      'score': instance.score,
    };
