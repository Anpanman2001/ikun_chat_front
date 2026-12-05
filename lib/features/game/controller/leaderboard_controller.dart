import 'package:flutter/foundation.dart';

import '../../../models/game_score.dart';
import '../../chat/service/chat_service.dart';

/// 排行榜弹窗状态：榜单、我的排名、加载与错误态。
class LeaderboardController extends ChangeNotifier {
  LeaderboardController() {
    load();
  }

  List<GameScore>? _list;
  Map<String, dynamic>? _myRank;
  String? _error;
  bool _loading = true;
  bool _disposed = false;

  List<GameScore>? get list => _list;
  Map<String, dynamic>? get myRank => _myRank;
  String? get error => _error;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();

    try {
      final results = await Future.wait([
        ChatService.getLeaderboard(),
        ChatService.getMyRank(),
      ]);
      _list = results[0] as List<GameScore>;
      _myRank = results[1] as Map<String, dynamic>;
    } catch (e) {
      debugPrint('加载排行榜失败: $e');
      _error = e.toString();
      _list = null;
      _myRank = null;
    }

    _loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
