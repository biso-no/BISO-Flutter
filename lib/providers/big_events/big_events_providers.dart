import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/print_migration.dart';
import '../../data/models/big_event_view.dart';
import '../../data/services/big_event_cache.dart';
import '../../data/services/big_events_api_client.dart';
import '../auth/auth_provider.dart';
import '../ui/locale_provider.dart';

final bigEventsApiProvider = Provider<BigEventsApi>(
  (ref) => BigEventsApiClient(),
);

final bigEventCacheProvider = Provider<BigEventCache>((ref) => BigEventCache());

/// The clock a saved view's time is read from. Tests override it.
final bigEventsClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Starts the timer that keeps an open trip fresh. Tests override it, or run
/// the real one under `fake_async`.
final bigEventsTimerProvider =
    Provider<Timer Function(Duration, void Function(Timer))>(
      (ref) => Timer.periodic,
    );

/// Whether the app is in front. The timer fetches only then; coming back to
/// the front fetches anyway. Tests override it, or drive the binding.
final bigEventsAppResumedProvider = Provider<bool Function()>(
  (ref) =>
      () => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
);

/// How often an open trip view fetches again.
const bigEventRefreshEvery = Duration(minutes: 5);

/// Whose big events these are: the signed-in student, or null. Separate so
/// tests can pin a student.
final bigEventsUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider.select((state) => state.signedInUserId)),
);

/// The language the API is asked for: `no`, or `en` for anything else.
String _apiLocale(Locale locale) => locale.languageCode == 'no' ? 'no' : 'en';

/// The signed-in student's big events whose phase isn't hidden, for the Home
/// card, named in the app language. Signed out, or on any failure, the list
/// is empty: Home never breaks over a trip.
final myBigEventsProvider = FutureProvider.autoDispose<List<BigEventSummary>>((
  ref,
) async {
  final userId = ref.watch(bigEventsUserIdProvider);
  if (userId == null || userId.isEmpty) return const [];
  final locale = ref.watch(localeProvider.select(_apiLocale));
  final api = ref.watch(bigEventsApiProvider);
  try {
    final events = await api.fetchMine(locale: locale);
    return [
      for (final event in events)
        if (event.phase != BigEventPhase.hidden) event,
    ];
  } catch (e) {
    logPrint('Big events could not be listed: $e');
    return const [];
  }
});

/// What the trip screen shows.
///
/// A [view] with [cachedAt] set was saved on this device at that time. With
/// [refreshing], a fetch is running behind it; otherwise the fetch failed
/// with [error] (`network`, `server`, `notDeployed`, or `unauthorized` while
/// signed in).
/// An [error] without a [view] is a state of its own: signed out
/// (`unauthorized`), not on the list, over, unavailable, or a failure with
/// nothing saved.
class BigEventViewState extends Equatable {
  const BigEventViewState({
    this.view,
    this.cachedAt,
    this.error,
    this.refreshing = false,
  });

  final BigEventView? view;
  final DateTime? cachedAt;
  final BigEventsApiErrorKind? error;
  final bool refreshing;

  @override
  List<Object?> get props => [view, cachedAt, error, refreshing];
}

/// One student's trip view of an event, in the app language.
///
/// A first look (opening the screen, another student, another language)
/// shows the view saved on this device at once, then the fetched one. A fetch
/// that fails on the network, the server, the token, a route not deployed yet
/// or anything unexpected keeps the saved view (this language's, else the
/// other's), marked with when it was saved.
///
/// Fetches again when the app returns to the front, every
/// [bigEventRefreshEvery] while watched and in front, and when the language
/// or the student changes.
class BigEventViewNotifier extends AsyncNotifier<BigEventViewState> {
  BigEventViewNotifier(this.slug);

  final String slug;

  /// Whether the next build comes from [refresh]. It keeps the view on
  /// screen rather than showing the saved one first.
  bool _nextBuildRefreshes = false;

  @override
  Future<BigEventViewState> build() async {
    final userId = ref.watch(bigEventsUserIdProvider);
    final locale = ref.watch(localeProvider.select(_apiLocale));
    final refreshes = _nextBuildRefreshes;
    _nextBuildRefreshes = false;
    if (userId == null || userId.isEmpty) {
      return const BigEventViewState(error: BigEventsApiErrorKind.unauthorized);
    }

    final build = _ViewBuild(userId: userId, locale: locale);
    final inFront = ref.watch(bigEventsAppResumedProvider);
    final lifecycle = AppLifecycleListener(onResume: _refreshWhenIdle);
    final ticker = ref.watch(bigEventsTimerProvider)(bigEventRefreshEvery, (_) {
      if (inFront()) _refreshWhenIdle();
    });
    ref.onDispose(() {
      build.live = false;
      lifecycle.dispose();
      ticker.cancel();
    });

    final api = ref.watch(bigEventsApiProvider);
    final cache = ref.watch(bigEventCacheProvider);
    final now = ref.watch(bigEventsClockProvider);

    if (!refreshes) {
      final saved = await cache.read(userId, slug, locale);
      // Shown while this build fetches; its result replaces it.
      if (saved != null && _stillFor(build)) {
        state = AsyncData(
          BigEventViewState(
            view: saved.view,
            cachedAt: saved.savedAt,
            refreshing: true,
          ),
        );
      }
    }
    return _fetch(build, api: api, cache: cache, now: now);
  }

  /// Fetches again, keeping the current view on screen meanwhile.
  Future<void> refresh() async {
    _nextBuildRefreshes = true;
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The failure is in `state`.
    }
  }

  void _refreshWhenIdle() {
    final busy = state.isLoading || (state.value?.refreshing ?? false);
    if (!busy) unawaited(refresh());
  }

  Future<BigEventViewState> _fetch(
    _ViewBuild build, {
    required BigEventsApi api,
    required BigEventCache cache,
    required DateTime Function() now,
  }) async {
    final _ViewBuild(:userId, :locale) = build;
    try {
      final view = await api.fetchView(slug, locale: locale);
      if (_stillFor(build)) {
        await cache.write(userId, slug, locale, view, savedAt: now());
      }
      return BigEventViewState(view: view);
    } on BigEventsApiException catch (e) {
      switch (e.kind) {
        // A 401 here is a token hiccup: the student is signed in.
        case BigEventsApiErrorKind.network ||
            BigEventsApiErrorKind.server ||
            BigEventsApiErrorKind.unauthorized ||
            BigEventsApiErrorKind.notDeployed:
          return _failed(build, cache, e.kind);
        case BigEventsApiErrorKind.notParticipant ||
            BigEventsApiErrorKind.notFound:
          await cache.clear(userId, slug);
          return BigEventViewState(error: e.kind);
      }
    } catch (e) {
      // Anything else (a reply that doesn't parse, a token that throws) is
      // the server's failure: the saved view stays, and so do the refreshes,
      // which an error state would stop.
      logPrint('Big event trip could not be read: $e');
      return _failed(build, cache, BigEventsApiErrorKind.server);
    }
  }

  /// A failed fetch: the saved view, if any, with [error].
  Future<BigEventViewState> _failed(
    _ViewBuild build,
    BigEventCache cache,
    BigEventsApiErrorKind error,
  ) async {
    final saved = await _saved(build, cache);
    return BigEventViewState(
      view: saved?.view,
      cachedAt: saved?.savedAt,
      error: error,
    );
  }

  /// The view to show after a failed fetch: the one saved in this language,
  /// else in the other (a language switch on the bus). Not read for a build
  /// the student has left: it is dropped anyway, and reading would sweep the
  /// next student's saved views as another account's.
  Future<BigEventCacheEntry?> _saved(
    _ViewBuild build,
    BigEventCache cache,
  ) async {
    if (!_stillFor(build)) return null;
    final _ViewBuild(:userId, :locale) = build;
    return await cache.read(userId, slug, locale) ??
        await cache.read(userId, slug, locale == 'no' ? 'en' : 'no');
  }

  /// Whether [build] is still the current one, for the student signed in
  /// now. The student is read afresh: this provider is invalidated only once
  /// [bigEventsUserIdProvider] recomputes, which can be after the sign-in
  /// that changed it, and a view fetched across that change must never be
  /// saved, or shown, as the previous student's.
  bool _stillFor(_ViewBuild build) =>
      build.live && ref.read(bigEventsUserIdProvider) == build.userId;
}

/// One build's student and language, and whether that build is current.
class _ViewBuild {
  _ViewBuild({required this.userId, required this.locale});

  final String userId;
  final String locale;
  bool live = true;
}

/// The signed-in student's trip view of an event, by slug.
final bigEventViewProvider = AsyncNotifierProvider.autoDispose
    .family<BigEventViewNotifier, BigEventViewState, String>(
      BigEventViewNotifier.new,
    );
