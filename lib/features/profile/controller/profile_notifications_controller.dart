import 'package:flutter/foundation.dart';

import 'package:chatfront/features/profile/model/profile_notification_item.dart';
import 'package:chatfront/features/profile/service/profile_notifications_repository.dart';

class ProfileNotificationsController extends ChangeNotifier {
  ProfileNotificationsController({ProfileNotificationsRepository? repository})
      : _repository = repository ?? ProfileNotificationsRepository();

  final ProfileNotificationsRepository _repository;

  List<ProfileNotificationItem> _items = const [];
  String _filter = 'all';
  bool _loading = true;

  bool get loading => _loading;
  String get filter => _filter;
  int get unreadCount => _items.where((item) => item.unread).length;

  List<ProfileNotificationItem> get visibleItems {
    return _items.where((item) {
      return _filter == 'all' || (_filter == 'unread' && item.unread);
    }).toList();
  }

  Future<void> initialize() async {
    _items = await _repository.fetchNotifications();
    _loading = false;
    notifyListeners();
  }

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  void markAllRead() {
    _items = _items.map((item) => item.copyWith(unread: false)).toList();
    notifyListeners();
  }
}
