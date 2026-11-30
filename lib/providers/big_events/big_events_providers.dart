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
/// card. Signed out, or on any failure, the list is empty: Home never breaks
/// over a trip.
final myBigEventsProvider = FutureProvider.autoDispose<List<BigEventSummary>>((
  ref,
) async {
  final userId = ref.watch(bigEventsUserIdProvider);
  if (userId == null || userId.isEmpty) return const [];
  final api = ref.watch(bigEventsApiProvider);
  try {
    final events = await api.fetchMine();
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
/// A [view] with [cachedAt] set is the last good view, saved at that time,
/// shown because a fetch just failed with [error] (`network` or `server`).
/// An [error] without a [view] is a state of its own: sign in, not on the
/// list, over, or unavailable.
class BigEventViewState extends Equatable {
  const BigEventViewState({this.view, this.cachedAt, this.error});

  final BigEventView? view;
  final DateTime? cachedAt;
  final BigEventsApiErrorKind? error;

  @override
  List<Object?> get props => [view, cachedAt, error];
}

/// One student's trip view of an event, in the app language.
///
/// Fetches again when the app returns to the foreground, every
/// [bigEventRefreshEvery] while watched, and when the language or the student
/// changes. A fetch that fails on the network or the server shows the last
/// good view from [BigEventCache] instead, marked with when it was saved.
class BigEventViewNotifier extends AsyncNotifier<BigEventViewState> {
  BigEventViewNotifier(this.slug);

  final String slug;

  @override
  Future<BigEventViewState> build() async {
    final userId = ref.watch(bigEventsUserIdProvider);
    final locale = ref.watch(localeProvider.select(_apiLocale));
    if (userId == null || userId.isEmpty) {
      return const BigEventViewState(error: BigEventsApiErrorKind.unauthorized);
    }

    final build = _ViewBuild(userId: userId, locale: locale);
    final lifecycle = AppLifecycleListener(onResume: _refreshUnlessLoading);
    final ticker = ref.watch(bigEventsTimerProvider)(
      bigEventRefreshEvery,
      (_) => _refreshUnlessLoading(),
    );
    ref.onDispose(() {
      build.live = false;
      lifecycle.dispose();
      ticker.cancel();
    });

    return _load(
      build,
      api: ref.watch(bigEventsApiProvider),
      cache: ref.watch(bigEventCacheProvider),
      now: ref.watch(bigEventsClockProvider),
    );
  }

  /// Fetches again, keeping the current view on screen meanwhile.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The failure is in `state`.
    }
  }

  void _refreshUnlessLoading() {
    if (!state.isLoading) unawaited(refresh());
  }

  Future<BigEventViewState> _load(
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
        case BigEventsApiErrorKind.network || BigEventsApiErrorKind.server:
          // A build the student has left is dropped anyway; reading would
          // sweep the next student's saved views as another account's.
          final saved = _stillFor(build)
              ? await cache.read(userId, slug, locale)
              : null;
          return BigEventViewState(
            view: saved?.view,
            cachedAt: saved?.savedAt,
            error: e.kind,
          );
        case BigEventsApiErrorKind.notParticipant ||
            BigEventsApiErrorKind.notFound:
          await cache.clear(userId, slug);
          return BigEventViewState(error: e.kind);
        case BigEventsApiErrorKind.unauthorized ||
            BigEventsApiErrorKind.notDeployed:
          return BigEventViewState(error: e.kind);
      }
    }
  }

  /// Whether [build] is still the current one, for the student signed in
  /// now. The student is read afresh: this provider is invalidated only once
  /// [bigEventsUserIdProvider] recomputes, which can be after the sign-in
  /// that changed it, and a view fetched across that change must never be
  /// saved as the previous student's.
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
