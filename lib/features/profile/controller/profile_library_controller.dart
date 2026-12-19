import 'package:flutter/foundation.dart';

import 'package:chatfront/core/localization/app_l10n.dart';
import 'package:chatfront/features/profile/model/profile_media_item.dart';
import 'package:chatfront/features/profile/service/profile_library_repository.dart';

class ProfileLibraryController extends ChangeNotifier {
  ProfileLibraryController({
    required this.userId,
    ProfileLibraryRepository? repository,
  }) : _repository = repository ?? ProfileLibraryRepository();

  final String userId;
  final ProfileLibraryRepository _repository;

  final Map<String, ProfileMediaItem> _catalog = {};
  List<String> _favoriteIds = const [];
  List<String> _historyIds = const [];

  String _query = '';
  String _workFilter = 'all';
  String _favoriteFilter = 'all';
  bool _loading = true;

  bool get loading => _loading;
  String get query => _query;
  String get workFilter => _workFilter;
  String get favoriteFilter => _favoriteFilter;

  List<ProfileMediaItem> get works {
    return _catalog.values.where((item) {
      final matchesQuery = _matchesQuery(item);
      final matchesFilter = _workFilter == 'all' ||
          (_workFilter == 'published' && item.tag == _tagPublic) ||
          (_workFilter == 'draft' && item.tag == _tagDraft);
      return matchesQuery && matchesFilter;
    }).toList();
  }

  List<ProfileMediaItem> get favorites {
    return _favoriteIds
        .map((id) => _catalog[id])
        .whereType<ProfileMediaItem>()
        .where((item) {
          final matchesQuery = _matchesQuery(item);
          final matchesFilter = _favoriteFilter == 'all' ||
              (_favoriteFilter == 'video' && item.isVideo) ||
              (_favoriteFilter == 'image' && !item.isVideo);
          return matchesQuery && matchesFilter;
        })
        .toList();
  }

  List<ProfileMediaItem> get history {
    return _historyIds
        .map((id) => _catalog[id])
        .whereType<ProfileMediaItem>()
        .where(_matchesQuery)
        .toList();
  }

  String _tagPublic = '';
  String _tagDraft = '';

  bool _matchesQuery(ProfileMediaItem item) {
    final keyword = _query.trim().toLowerCase();
    if (keyword.isEmpty) return true;
    return item.title.toLowerCase().contains(keyword) ||
        item.subtitle.toLowerCase().contains(keyword);
  }

  Future<void> initialize() async {
    _buildCatalog();
    final results = await Future.wait([
      _repository.loadFavoriteIds(userId),
      _repository.loadHistoryIds(userId),
    ]);
    _favoriteIds = results[0];
    _historyIds = results[1];
    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setWorkFilter(String value) {
    _workFilter = value;
    notifyListeners();
  }

  void setFavoriteFilter(String value) {
    _favoriteFilter = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final ids = List<String>.from(_favoriteIds);
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.insert(0, id);
    }
    _favoriteIds = ids;
    await _repository.saveFavoriteIds(userId, ids);
    notifyListeners();
  }

  Future<void> recordWatch(String id) async {
    final ids = List<String>.from(_historyIds)..remove(id);
    ids.insert(0, id);
    _historyIds = ids;
    await _repository.saveHistoryIds(userId, ids);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _historyIds = const [];
    await _repository.saveHistoryIds(userId, const []);
    notifyListeners();
  }

  void _buildCatalog() {
    final l10n = AppL10n.require;
    _tagPublic = l10n.profileMediaTagPublic;
    _tagDraft = l10n.profileMediaTagDraft;

    void add(
      String id, {
      required String title,
      required String subtitle,
      required String meta,
      required String tag,
      required ProfileMediaTone tone,
      int progress = 0,
      bool isVideo = true,
    }) {
      _catalog[id] = ProfileMediaItem(
        id: id,
        title: title,
        subtitle: subtitle,
        meta: meta,
        tag: tag,
        tone: tone,
        progress: progress,
        isVideo: isVideo,
      );
    }

    const dateOne = '2026-12-12';
    const dateTwo = '2026-12-08';
    const dateThree = '2026-11-30';
    const dateFour = '2026-11-22';

    add(
      'w1',
      title: l10n.profileMediaWork1Title,
      subtitle: l10n.videoPublishedAt(dateOne),
      meta: l10n.profileMediaStats('12000', '860'),
      tag: _tagPublic,
      tone: ProfileMediaTone.primary,
    );
    add(
      'w2',
      title: l10n.profileMediaWork2Title,
      subtitle: l10n.videoPublishedAt(dateTwo),
      meta: l10n.profileMediaStats('8600', '542'),
      tag: _tagPublic,
      tone: ProfileMediaTone.info,
    );
    add(
      'w3',
      title: l10n.profileMediaWork3Title,
      subtitle: l10n.videoPublishedAt(dateThree),
      meta: l10n.profileMediaStats('5100', '318'),
      tag: _tagDraft,
      tone: ProfileMediaTone.warning,
    );
    add(
      'w4',
      title: l10n.profileMediaWork4Title,
      subtitle: l10n.videoPublishedAt(dateFour),
      meta: l10n.profileMediaStats('3700', '204'),
      tag: _tagPublic,
      tone: ProfileMediaTone.success,
    );

    final author = l10n.profileMediaAuthor(l10n.settingsAccountName);
    add(
      'f2',
      title: l10n.profileMediaFavorite1Title,
      subtitle: author,
      meta: '12:36',
      tag: _tagPublic,
      tone: ProfileMediaTone.primary,
    );
    add(
      'f3',
      title: l10n.profileMediaFavorite2Title,
      subtitle: author,
      meta: '08:42',
      tag: _tagPublic,
      tone: ProfileMediaTone.warning,
      isVideo: false,
    );
    add(
      'f6',
      title: l10n.profileMediaFavorite3Title,
      subtitle: author,
      meta: '15:20',
      tag: _tagPublic,
      tone: ProfileMediaTone.info,
    );
    add(
      'f8',
      title: l10n.profileMediaFavorite4Title,
      subtitle: author,
      meta: '06:18',
      tag: _tagPublic,
      tone: ProfileMediaTone.success,
    );

    _catalog['w1'] = _catalog['w1']!.copyWithForHistory(
      subtitle: '${l10n.profileMediaToday}20:18',
      meta: l10n.profileMediaProgress(78),
      progress: 78,
    );
    _catalog['w4'] = _catalog['w4']!.copyWithForHistory(
      subtitle: '${l10n.profileMediaToday}12:05',
      meta: l10n.profileMediaProgress(45),
      progress: 45,
    );
    _catalog['f3'] = _catalog['f3']!.copyWithForHistory(
      subtitle: '${l10n.profileMediaYesterday}21:30',
      meta: l10n.profileMediaProgress(100),
      progress: 100,
    );
    _catalog['f8'] = _catalog['f8']!.copyWithForHistory(
      subtitle: '${l10n.profileMediaYesterday}08:10',
      meta: l10n.profileMediaProgress(32),
      progress: 32,
    );
  }
}

extension on ProfileMediaItem {
  ProfileMediaItem copyWithForHistory({
    required String subtitle,
    required String meta,
    required int progress,
  }) {
    return ProfileMediaItem(
      id: id,
      title: title,
      subtitle: subtitle,
      meta: meta,
      tag: tag,
      tone: tone,
      progress: progress,
      isVideo: isVideo,
    );
  }
}
