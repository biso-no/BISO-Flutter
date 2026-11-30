import 'dart:convert';

import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/providers/big_events/big_event_checklist_provider.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_value.dart';

const _slug = 'wg-2027';
const _network = BigEventsApiException(BigEventsApiErrorKind.network);

class _FakeApi implements BigEventsApi {
  List<BigEventSummary> mine = const [];
  Object? mineFailure;
  int mineCalls = 0;

  BigEventView? view;
  Object? viewFailure;
  final List<String> viewLocales = [];

  int get viewCalls => viewLocales.length;

  @override
  Future<List<BigEventSummary>> fetchMine() async {
    mineCalls++;
    if (mineFailure case final failure?) throw failure;
    return mine;
  }

  @override
  Future<BigEventView> fetchView(String slug, {required String locale}) async {
    viewLocales.add(locale);
    if (viewFailure case final failure?) throw failure;
    return view!;
  }
}

class _Locale extends Notifier<Locale> implements LocaleNotifier {
  _Locale(this._initial);

  final String _initial;

  @override
  Locale build() => Locale(_initial);

  @override
  Future<void> setLocale(String languageCode) async =>
      state = Locale(languageCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

BigEventView _view(String name) => BigEventView(
  event: BigEventInfo(
    slug: _slug,
    name: name,
    startsAt: DateTime.utc(2027, 1, 24, 10),
    endsAt: DateTime.utc(2027, 1, 27, 15),
    travel: true,
  ),
  phase: const BigEventPhaseInfo(
    phase: BigEventPhase.before,
    days: 4,
    daysToGo: 3,
  ),
  me: const BigEventMe(firstName: 'Ada', connected: true),
  checklist: const [
    BigEventChecklistItem(id: 'c1', text: 'Pack'),
    BigEventChecklistItem(id: 'c2', text: 'Sleep'),
  ],
);

BigEventSummary _summary(String slug, BigEventPhase phase) => BigEventSummary(
  slug: slug,
  name: slug,
  phase: phase,
  startsAt: DateTime.utc(2027, 1, 24),
  endsAt: DateTime.utc(2027, 1, 27),
  daysToGo: 3,
);

final _t0 = DateTime.utc(2027, 1, 20, 8, 30);

/// The app with [api], a signed-in student who can change, and a clock
/// that reads [_App.now].
class _App {
  _App(_FakeApi api, {String? userId = 'u1', String locale = 'no'})
    : _user = testValueProvider<String?>(userId) {
    container = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        bigEventsApiProvider.overrideWithValue(api),
        bigEventsClockProvider.overrideWithValue(() => now),
        bigEventsUserIdProvider.overrideWith((ref) => ref.watch(_user)),
        localeProvider.overrideWith(() => _Locale(locale)),
      ],
    );
    addTearDown(container.dispose);
  }

  final NotifierProvider<TestValue<String?>, String?> _user;
  late final ProviderContainer container;
  DateTime now = _t0;

  void signIn(String? userId) => container.read(_user.notifier).state = userId;

  /// Watches the trip view, as the screen does, and returns its next value.
  Future<BigEventViewState> view() {
    container.listen(bigEventViewProvider(_slug), (_, _) {});
    return container.read(bigEventViewProvider(_slug).future);
  }

  Future<void> refresh() =>
      container.read(bigEventViewProvider(_slug).notifier).refresh();

  BigEventViewState? get current =>
      container.read(bigEventViewProvider(_slug)).value;
}

Future<Set<String>> _viewKeys() async => (await SharedPreferences.getInstance())
    .getKeys()
    .where((key) => key.startsWith('big_event_view_'))
    .toSet();

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = _FakeApi()..view = _view('WG');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
  });

  group('myBigEventsProvider', () {
    Future<List<BigEventSummary>> mine(_App app) {
      app.container.listen(myBigEventsProvider, (_, _) {});
      return app.container.read(myBigEventsProvider.future);
    }

    test('signed out lists no big events', () async {
      api.mine = [_summary(_slug, BigEventPhase.before)];

      expect(await mine(_App(api, userId: null)), isEmpty);
      expect(api.mineCalls, 0);
    });

    test('lists my big events, leaving out hidden ones', () async {
      api.mine = [
        _summary(_slug, BigEventPhase.before),
        _summary('draft', BigEventPhase.hidden),
        _summary('fadder', BigEventPhase.during),
      ];

      expect(await mine(_App(api)), [
        _summary(_slug, BigEventPhase.before),
        _summary('fadder', BigEventPhase.during),
      ]);
    });

    test('an error lists no big events, so Home never breaks', () async {
      api.mineFailure = _network;
      expect(await mine(_App(api)), isEmpty);

      api.mineFailure = StateError('unexpected');
      expect(await mine(_App(api)), isEmpty);
    });
  });

  group('bigEventViewProvider', () {
    test('fetches the view in the app language', () async {
      final app = _App(api);

      expect(await app.view(), BigEventViewState(view: _view('WG')));
      expect(api.viewLocales, ['no']);
    });

    test('refetches when the language changes', () async {
      final app = _App(api);
      await app.view();

      await app.container.read(localeProvider.notifier).setLocale('en');
      await app.view();

      expect(api.viewLocales, ['no', 'en']);
    });

    test('signed out asks to sign in without fetching', () async {
      final app = _App(api, userId: null);

      expect(
        await app.view(),
        const BigEventViewState(error: BigEventsApiErrorKind.unauthorized),
      );
      expect(api.viewCalls, 0);
    });

    test('shows the cached view when offline', () async {
      final app = _App(api);
      await app.view();

      app.now = _t0.add(const Duration(hours: 2));
      api.viewFailure = _network;
      await app.refresh();
      expect(
        app.current,
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.network,
        ),
      );

      // Opened again on the bus, and with the server down.
      expect(
        await _App(api).view(),
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.network,
        ),
      );
      api.viewFailure = const BigEventsApiException(
        BigEventsApiErrorKind.server,
        statusCode: 500,
      );
      expect(
        await _App(api).view(),
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.server,
        ),
      );

      // Nothing was saved in English.
      api.viewFailure = _network;
      expect(
        await _App(api, locale: 'en').view(),
        const BigEventViewState(error: BigEventsApiErrorKind.network),
      );
    });

    test('cache and ticks are per account', () async {
      final app = _App(api);
      final c = app.container;
      final ticks = bigEventChecklistProvider(_slug);
      c.listen(ticks, (_, _) {});
      await app.view();
      await c.read(ticks.notifier).loaded;
      await c.read(ticks.notifier).toggle('c1');
      expect(c.read(ticks), {'c1'});

      api.viewFailure = _network;
      app.signIn('u2');
      expect(
        await app.view(),
        const BigEventViewState(error: BigEventsApiErrorKind.network),
      );
      await c.read(ticks.notifier).loaded;
      expect(c.read(ticks), isEmpty);
      await c.read(ticks.notifier).toggle('c2');

      app.signIn('u1');
      await c.read(ticks.notifier).loaded;
      expect(c.read(ticks), {'c1'});

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('big_event_checklist_u1_$_slug'), ['c1']);
      expect(prefs.getStringList('big_event_checklist_u2_$_slug'), ['c2']);
      // Another account used the cache, so the first account's view is gone.
      expect(await _viewKeys(), isEmpty);
    });

    test('clears the cache on not_participant', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'big_event_view_u1_${_slug}_en': jsonEncode({
          'savedAt': _t0.toIso8601String(),
          'view': _view('WG').toJson(),
        }),
        'big_event_view_u1_other_no': jsonEncode({
          'savedAt': _t0.toIso8601String(),
          'view': _view('Other').toJson(),
        }),
      });
      final app = _App(api);
      await app.view();
      expect(await _viewKeys(), hasLength(3));

      api.viewFailure = const BigEventsApiException(
        BigEventsApiErrorKind.notParticipant,
        statusCode: 403,
      );
      await app.refresh();
      expect(
        app.current,
        const BigEventViewState(error: BigEventsApiErrorKind.notParticipant),
      );
      expect(await _viewKeys(), {'big_event_view_u1_other_no'});

      api.viewFailure = _network;
      await app.refresh();
      expect(
        app.current,
        const BigEventViewState(error: BigEventsApiErrorKind.network),
      );
    });

    test('clears the cache when the trip is over', () async {
      final app = _App(api);
      await app.view();

      api.viewFailure = const BigEventsApiException(
        BigEventsApiErrorKind.notFound,
        statusCode: 404,
      );
      await app.refresh();

      expect(
        app.current,
        const BigEventViewState(error: BigEventsApiErrorKind.notFound),
      );
      expect(await _viewKeys(), isEmpty);
    });

    test('an unexpected failure is an error', () async {
      api.viewFailure = StateError('unexpected');
      final app = _App(api);

      await expectLater(app.view(), throwsStateError);
      expect(
        app.container.read(bigEventViewProvider(_slug)).error,
        isStateError,
      );
    });

    test('refreshes on resume and every five minutes', () {
      fakeAsync((async) {
        final app = _App(api);
        final watching = app.container.listen(
          bigEventViewProvider(_slug),
          (_, _) {},
        );
        async.flushMicrotasks();
        expect(api.viewCalls, 1);

        async.elapse(const Duration(minutes: 4, seconds: 59));
        expect(api.viewCalls, 1);
        async.elapse(const Duration(seconds: 1));
        expect(api.viewCalls, 2);
        expect(app.current, BigEventViewState(view: _view('WG')));
        async.elapse(const Duration(minutes: 5));
        expect(api.viewCalls, 3);

        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          binding.handleAppLifecycleStateChanged(state);
        }
        async.flushMicrotasks();
        expect(api.viewCalls, 4);

        // Closed: no more fetches.
        watching.close();
        async.elapse(const Duration(minutes: 20));
        binding
          ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
          ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        async.flushMicrotasks();
        expect(api.viewCalls, 4);
      });
    });
  });
}
