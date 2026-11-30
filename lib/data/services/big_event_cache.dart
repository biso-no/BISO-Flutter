import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/print_migration.dart';
import '../models/big_event_view.dart';

/// A trip view kept on the device, and when it was saved.
typedef BigEventCacheEntry = ({BigEventView view, DateTime savedAt});

/// The last good trip view per account, event and language, so the screen
/// still works on a bus with no coverage.
///
/// Stored in SharedPreferences under
/// `big_event_view_<userId>_<slug>_<locale>` as JSON
/// `{savedAt, view}`. An account only ever reads its own keys, and the first
/// time an account uses the cache, every other account's views go.
class BigEventCache {
  BigEventCache({Future<SharedPreferences> Function()? prefs})
    : _prefs = prefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefs;

  static const _prefix = 'big_event_view_';
  static const _locales = ['no', 'en'];

  static String _key(String userId, String slug, String locale) =>
      '$_prefix${userId}_${slug}_$locale';

  /// [userId]'s saved view of [slug] in [locale], or null.
  Future<BigEventCacheEntry?> read(
    String userId,
    String slug,
    String locale,
  ) async {
    try {
      final prefs = await _prefs();
      await _dropOtherAccounts(prefs, userId);
      final raw = prefs.getString(_key(userId, slug, locale));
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
      await _dropOtherAccounts(prefs, userId);
      await prefs.setString(
        _key(userId, slug, locale),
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
      for (final locale in _locales) {
        await prefs.remove(_key(userId, slug, locale));
      }
    } catch (e) {
      logPrint('A saved big event view could not be cleared: $e');
    }
  }

  /// Removes the views saved for any account but [userId]: one account's
  /// trip never stays on the device for the next.
  Future<void> _dropOtherAccounts(
    SharedPreferences prefs,
    String userId,
  ) async {
    final own = '$_prefix${userId}_';
    final others = [
      for (final key in prefs.getKeys())
        if (key.startsWith(_prefix) && !key.startsWith(own)) key,
    ];
    for (final key in others) {
      await prefs.remove(key);
    }
  }
}
