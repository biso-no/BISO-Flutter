import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logging/print_migration.dart';
import '../../core/utils/oslo_time.dart';
import '../../data/models/big_event_view.dart';
import '../../data/services/big_event_cache.dart';
import '../../data/services/big_events_api_client.dart';
import '../auth/auth_provider.dart';
import '../ui/locale_provider.dart';

final bigEventsApiProvider = Provider<BigEventsApi>(
  (ref) => BigEventsApiClient(),
);

final bigEventCacheProvider = Provider<BigEventCache>(
  (ref) => BigEventCache(now: ref.watch(bigEventsClockProvider)),
);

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
/// card, named in the app language.
///
/// The Home card is the way into the trip, so the last good list is kept per
/// account (R14): when the list can't be fetched (no coverage, the server
/// down, a token hiccup, the route not deployed yet) the saved one shows.
/// Signed out, or with nothing saved, the list is empty: Home never breaks
/// over a trip. A list that loads also saves each event's trip in the
/// background, so a student who has only seen Home has the trip offline too.
final myBigEventsProvider = FutureProvider.autoDispose<List<BigEventSummary>>((
  ref,
) async {
  final userId = ref.watch(bigEventsUserIdProvider);
  if (userId == null || userId.isEmpty) return const [];
  final locale = ref.watch(localeProvider.select(_apiLocale));
  final api = ref.watch(bigEventsApiProvider);
  final cache = ref.watch(bigEventCacheProvider);
  final now = ref.watch(bigEventsClockProvider);
  // Whether the student is still the one signed in. Nothing is read or saved
  // for a student who has left: reading as them would drop the next
  // student's saved trips as another account's.
  bool stillFor() => ref.mounted && ref.read(bigEventsUserIdProvider) == userId;

  Future<List<BigEventSummary>> saved() async {
    if (!stillFor()) return const [];
    return [
      for (final event in await cache.readList(userId) ?? const [])
        _countedFrom(event, now()),
    ];
  }

  final List<BigEventSummary> events;
  try {
    events = [
      for (final event in await api.fetchMine(locale: locale))
        if (event.phase != BigEventPhase.hidden) event,
    ];
  } on BigEventsApiException catch (e) {
    logPrint('Big events could not be listed: $e');
    return switch (e.kind) {
      BigEventsApiErrorKind.notParticipant ||
      BigEventsApiErrorKind.notFound => const [],
      _ => await saved(),
    };
  } catch (e) {
    logPrint('Big events could not be listed: $e');
    return saved();
  }

  if (stillFor()) {
    await cache.writeList(userId, events);
    for (final event in events) {
      unawaited(
        _saveTripAhead(
          api,
          cache,
          userId: userId,
          slug: event.slug,
          locale: locale,
          now: now,
          stillFor: stillFor,
        ),
      );
    }
  }
  return events;
});

/// [event] from a saved list, with a countdown counted from today rather
/// than from the day it was saved, as the server counts it (Oslo days to the
/// first day). From the first day on, no count.
BigEventSummary _countedFrom(BigEventSummary event, DateTime now) {
  if (event.phase != BigEventPhase.before) return event;
  final days = osloCalendarDay(event.startsAt)
      .difference(osloToday(now))
      .inDays;
  return BigEventSummary(
    slug: event.slug,
    name: event.name,
    phase: event.phase,
    startsAt: event.startsAt,
    endsAt: event.endsAt,
    daysToGo: days > 0 ? days : null,
  );
}

/// Fetches and saves [slug]'s trip in [locale], so it opens offline though
/// the student never opened it. A failure is ignored: the trip screen
/// fetches for itself.
Future<void> _saveTripAhead(
  BigEventsApi api,
  BigEventCache cache, {
  required String userId,
  required String slug,
  required String locale,
  required DateTime Function() now,
  required bool Function() stillFor,
}) async {
  try {
    final view = await api.fetchView(slug, locale: locale);
    if (stillFor()) {
      await cache.write(userId, slug, locale, view, savedAt: now());
    }
  } catch (e) {
    logPrint('A big event trip could not be saved ahead: $e');
  }
}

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

/// The slug of the trip [location] opens, on its screen or one of its pages
/// (`/big-events/<slug>/…`), or null.
String? bigEventSlugAt(String location) {
  final segments = Uri.tryParse(location)?.pathSegments ?? const [];
  if (segments.length < 2 || segments.first != 'big-events') return null;
  return segments[1].isEmpty ? null : segments[1];
}

/// Fetches a trip again when a link to it, or to one of its pages, arrives
/// while it is open: a push tapped with the trip on screen must show what
/// changed, a moved bus first of all (R16). A trip that isn't open fetches
/// when its screen opens.
void refreshOpenBigEvent(ProviderContainer container, String location) {
  final slug = bigEventSlugAt(location);
  if (slug == null) return;
  final trip = bigEventViewProvider(slug);
  final open = container
      .allProviders(family: bigEventViewProvider)
      .any((reference) => reference.provider == trip);
  if (open) unawaited(container.read(trip.notifier).refresh());
}
