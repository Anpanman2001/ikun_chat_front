import 'package:chatfront/core/storage/preferences_store.dart';

class ProfileLibraryRepository {
  static const _favoritePrefix = 'profile_favorites_';
  static const _historyPrefix = 'profile_history_';

  static const List<String> defaultFavoriteIds = ['f2', 'f3', 'f6', 'f8'];
  static const List<String> defaultHistoryIds = ['w1', 'w4', 'f3', 'f8'];

  Future<List<String>> loadFavoriteIds(String userId) async {
    final stored = await PreferencesStore.readStringList(
      '$_favoritePrefix$userId',
      fallback: defaultFavoriteIds,
    );
    return stored.isEmpty ? List<String>.from(defaultFavoriteIds) : stored;
  }

  Future<void> saveFavoriteIds(String userId, List<String> ids) async {
    await PreferencesStore.writeStringList('$_favoritePrefix$userId', ids);
  }

  Future<List<String>> loadHistoryIds(String userId) async {
    final stored = await PreferencesStore.readStringList(
      '$_historyPrefix$userId',
      fallback: defaultHistoryIds,
    );
    return stored.isEmpty ? List<String>.from(defaultHistoryIds) : stored;
  }

  Future<void> saveHistoryIds(String userId, List<String> ids) async {
    await PreferencesStore.writeStringList('$_historyPrefix$userId', ids);
  }
}
