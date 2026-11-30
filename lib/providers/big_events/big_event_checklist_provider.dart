import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/print_migration.dart';
import '../../data/services/big_event_cache.dart';
import 'big_events_providers.dart';

String _key(String userId, String slug) =>
    BigEventCache.checklistKey(userId, slug);

/// The checklist items the student has ticked for an event, by item id.
///
/// Kept on this device only, per student, in SharedPreferences under
/// `big_event_checklist_<userId>_<slug>` as a list of ids. Signed out, ticks
/// are kept in memory only. Ids the event no longer lists are kept but never
/// shown: the screen shows ticks only for the items in the view.
/// [BigEventCache] drops them a week after the trip and at sign-out.
///
/// Rebuilds, and rereads, when the student changes. Each build keeps its
/// student and ticks in its own [_TickStore], so a read or write still running
/// for the previous student can never reach the next one.
class BigEventChecklistNotifier extends Notifier<Set<String>> {
  BigEventChecklistNotifier(this.slug);

  final String slug;

  late _TickStore _store;

  @override
  Set<String> build() {
    final store = _store = _TickStore(ref.watch(bigEventsUserIdProvider));
    // Set as soon as the student changes, before any rebuild.
    ref.onDispose(() => store.disposed = true);
    store.loaded = _load(store);
    return const {};
  }

  /// Completes once the stored ticks have been read.
  Future<void> get loaded => _store.loaded;

  /// Ticks [id], or unticks it when it is ticked.
  Future<void> toggle(String id) async {
    final store = _store;
    await store.loaded;
    if (!store.ticks.remove(id)) store.ticks.add(id);
    _publish(store);
    await _save(store);
  }

  Future<void> _load(_TickStore store) async {
    final userId = store.userId;
    if (userId == null || userId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_key(userId, slug));
      if (stored == null) return;
      store.ticks.addAll(stored);
      _publish(store);
    } catch (e) {
      logPrint('Big event checklist ticks could not be read: $e');
    }
  }

  Future<void> _save(_TickStore store) async {
    final userId = store.userId;
    if (userId == null || userId.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key(userId, slug), store.ticks.toList());
    } catch (e) {
      logPrint('Big event checklist ticks could not be saved: $e');
    }
  }

  /// Shows [store]'s ticks, unless the build it belongs to is gone. The
  /// student is compared too: this provider is invalidated only once
  /// [bigEventsUserIdProvider] recomputes, which can be after the sign-in
  /// that changed it.
  void _publish(_TickStore store) {
    if (store.disposed ||
        !ref.mounted ||
        ref.read(bigEventsUserIdProvider) != store.userId) {
      return;
    }
    state = Set.unmodifiable(store.ticks);
  }
}

/// One build's student and ticks.
class _TickStore {
  _TickStore(this.userId);

  final String? userId;
  final Set<String> ticks = {};
  late Future<void> loaded;

  /// Whether the build this store belongs to has been invalidated.
  bool disposed = false;
}

/// The signed-in student's ticked checklist items for an event, by slug.
final bigEventChecklistProvider = NotifierProvider.autoDispose
    .family<BigEventChecklistNotifier, Set<String>, String>(
      BigEventChecklistNotifier.new,
    );
