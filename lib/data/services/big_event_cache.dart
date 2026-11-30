import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/print_migration.dart';
import '../models/big_event_view.dart';

/// A trip view kept on the device, and when it was saved.
typedef BigEventCacheEntry = ({BigEventView view, DateTime savedAt});

/// What the device keeps of a student's big events, so the Home card and the
/// trip screen still work on a bus with no coverage: the last good trip view
/// per account, event and language, and the last good list of the account's
/// events.
///
/// Stored in SharedPreferences as JSON, under
/// `big_event_view_<userId>_<slug>_<locale>` (`{savedAt, view}`) and
/// `big_event_list_<userId>` (`{events}`). An account only ever reads its own
/// keys, and the first time an account uses the cache, every other account's
/// views and list go.
///
/// Nothing outlives the trip (R17): each use drops the account's views, list
/// entries and checklist ticks (`big_event_checklist_<userId>_<slug>`) of
/// trips that ended more than [keepAfterEnd] ago, and sign-out forgets the
/// account altogether ([clearAccount]). A saved trip holds roommates' names
/// and contact phones.
class BigEventCache {
  BigEventCache({
    Future<SharedPreferences> Function()? prefs,
    DateTime Function()? now,
  }) : _prefs = prefs ?? SharedPreferences.getInstance,
       _now = now ?? DateTime.now;

  final Future<SharedPreferences> Function() _prefs;
  final DateTime Function() _now;

  /// How long after its end a trip stays on the device: as long as the
  /// server still shows it.
  static const keepAfterEnd = Duration(days: 7);

  static const _viewPrefix = 'big_event_view_';
  static const _listPrefix = 'big_event_list_';
  static const _checklistPrefix = 'big_event_checklist_';
  static const _locales = ['no', 'en'];

  static String _viewKey(String userId, String slug, String locale) =>
      '$_viewPrefix${userId}_${slug}_$locale';

  static String _listKey(String userId) => '$_listPrefix$userId';

  /// Where [userId]'s ticks on [slug]'s checklist are kept.
  static String checklistKey(String userId, String slug) =>
      '$_checklistPrefix${userId}_$slug';

  /// [userId]'s saved view of [slug] in [locale], or null.
  Future<BigEventCacheEntry?> read(
    String userId,
    String slug,
    String locale,
  ) async {
    try {
      final prefs = await _prefs();
      await _tidy(prefs, userId);
      final raw = prefs.getString(_viewKey(userId, slug, locale));
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final savedAt = DateTime.tryParse('${decoded['savedAt']}');
      final view = decoded['view'];
      if (savedAt == null || view is! Map<String, dynamic>) return null;
      return (view: BigEventView.fromJson(view), savedAt: savedAt);
    } catch (e) {
      logPrint('A saved big event view could not be read: $e');
      return null;
    }
  }

  /// Saves [view] as [userId]'s last good view of [slug] in [locale].
  Future<void> write(
    String userId,
    String slug,
    String locale,
    BigEventView view, {
    required DateTime savedAt,
  }) async {
    try {
      final prefs = await _prefs();
      await _tidy(prefs, userId);
      if (_isOver(view.event.endsAt)) return;
      await prefs.setString(
        _viewKey(userId, slug, locale),
        jsonEncode({
          'savedAt': savedAt.toUtc().toIso8601String(),
          'view': view.toJson(),
        }),
      );
    } catch (e) {
      logPrint('A big event view could not be saved: $e');
    }
  }

  /// Forgets [userId]'s views of [slug] in every language.
  Future<void> clear(String userId, String slug) async {
    try {
      final prefs = await _prefs();
      await _tidy(prefs, userId);
      for (final locale in _locales) {
        await prefs.remove(_viewKey(userId, slug, locale));
      }
    } catch (e) {
      logPrint('A saved big event view could not be cleared: $e');
    }
  }

  /// [userId]'s last good list of big events, or null when none is saved.
  Future<List<BigEventSummary>?> readList(String userId) async {
    try {
      final prefs = await _prefs();
      await _tidy(prefs, userId);
      return _list(prefs.getString(_listKey(userId)));
    } catch (e) {
      logPrint('A saved big event list could not be read: $e');
      return null;
    }
  }

  /// Saves [events] as [userId]'s last good list. An empty list forgets the
  /// saved one: the server said there is nothing.
  Future<void> writeList(String userId, List<BigEventSummary> events) async {
    try {
      final prefs = await _prefs();
      await _tidy(prefs, userId);
      await _putList(prefs, userId, [
        for (final event in events)
          if (!_isOver(event.endsAt)) event,
      ]);
    } catch (e) {
      logPrint('A big event list could not be saved: $e');
    }
  }

  /// Forgets everything kept for [userId]: their trip views, their list and
  /// their checklist ticks. Sign-out calls it.
  Future<void> clearAccount(String userId) async {
    try {
      final prefs = await _prefs();
      final views = '$_viewPrefix${userId}_';
      final ticks = '$_checklistPrefix${userId}_';
      final keys = [
        for (final key in prefs.getKeys())
          if (key.startsWith(views) ||
              key.startsWith(ticks) ||
              key == _listKey(userId))
            key,
      ];
      for (final key in keys) {
        await prefs.remove(key);
      }
    } catch (e) {
      logPrint("An account's big events could not be cleared: $e");
    }
  }

  Future<void> _tidy(SharedPreferences prefs, String userId) async {
    await _dropOtherAccounts(prefs, userId);
    await _dropPastTrips(prefs, userId);
  }

  /// Removes the views and lists saved for any account but [userId]: one
  /// account's trip never stays on the device for the next.
  Future<void> _dropOtherAccounts(
    SharedPreferences prefs,
    String userId,
  ) async {
    final ownViews = '$_viewPrefix${userId}_';
    final ownList = _listKey(userId);
    final others = [
      for (final key in prefs.getKeys())
        if ((key.startsWith(_viewPrefix) && !key.startsWith(ownViews)) ||
            (key.startsWith(_listPrefix) && key != ownList))
          key,
    ];
    for (final key in others) {
      await prefs.remove(key);
    }
  }

  /// Removes [userId]'s views, list entries and checklist ticks of trips
  /// that ended more than [keepAfterEnd] ago.
  Future<void> _dropPastTrips(SharedPreferences prefs, String userId) async {
    final over = <String>{};

    final ownViews = '$_viewPrefix${userId}_';
    final views = [
      for (final key in prefs.getKeys())
        if (key.startsWith(ownViews)) key,
    ];
    for (final key in views) {
      final endsAt = _viewEnd(prefs, key);
      if (endsAt == null || !_isOver(endsAt)) continue;
      await prefs.remove(key);
      // `<slug>_<locale>`: slugs have no `_`.
      final rest = key.substring(ownViews.length);
      final cut = rest.lastIndexOf('_');
      over.add(cut < 0 ? rest : rest.substring(0, cut));
    }

    final listed = _list(prefs.getString(_listKey(userId))) ?? const [];
    final kept = [
      for (final event in listed)
        if (!_isOver(event.endsAt)) event,
    ];
    if (kept.length != listed.length) {
      over.addAll([
        for (final event in listed)
          if (_isOver(event.endsAt)) event.slug,
      ]);
      await _putList(prefs, userId, kept);
    }

    for (final slug in over) {
      await prefs.remove(checklistKey(userId, slug));
    }
  }

  Future<void> _putList(
    SharedPreferences prefs,
    String userId,
    List<BigEventSummary> events,
  ) async {
    if (events.isEmpty) {
      await prefs.remove(_listKey(userId));
      return;
    }
    await prefs.setString(
      _listKey(userId),
      jsonEncode({
        'events': [for (final event in events) event.toJson()],
      }),
    );
  }

  /// Whether a trip that ends at [endsAt] has been over for longer than
  /// [keepAfterEnd].
  bool _isOver(DateTime endsAt) => _now().isAfter(endsAt.add(keepAfterEnd));

  /// The events in a saved list, or null when there is none to read.
  static List<BigEventSummary>? _list(String? raw) {
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      final events = decoded is Map ? decoded['events'] : null;
      if (events is! List) return null;
      return [
        for (final event in events)
          if (event is Map<String, dynamic>) BigEventSummary.fromJson(event),
      ];
    } catch (_) {
      return null;
    }
  }

  /// When the trip saved under [key] ends, or null when it can't be read.
  static DateTime? _viewEnd(SharedPreferences prefs, String key) {
    try {
      final decoded = jsonDecode(prefs.getString(key) ?? '');
      final view = decoded is Map ? decoded['view'] : null;
      final event = view is Map ? view['event'] : null;
      final endsAt = event is Map ? event['endsAt'] : null;
      return endsAt is String ? DateTime.tryParse(endsAt) : null;
    } catch (_) {
      return null;
    }
  }
}
