import 'dart:convert';

import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/providers/big_events/big_event_checklist_provider.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/big_events_fakes.dart';

const _slug = bigEventSlug;
const _network = bigEventsNetworkFailure;
final _t0 = bigEventsT0;
BigEventView _view(String name) => bigEventView(name);

BigEventSummary _summary(String slug, BigEventPhase phase) => BigEventSummary(
  slug: slug,
  name: slug,
  phase: phase,
  startsAt: DateTime.utc(2027, 1, 24),
  endsAt: DateTime.utc(2027, 1, 27),
  daysToGo: 3,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBigEventsApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = FakeBigEventsApi()..view = _view('WG');
  });

  group('myBigEventsProvider', () {
    Future<List<BigEventSummary>> mine(BigEventsTestApp app) {
      app.container.listen(myBigEventsProvider, (_, _) {});
      return app.container.read(myBigEventsProvider.future);
    }

    test('signed out lists no big events', () async {
      api.mine = [_summary(_slug, BigEventPhase.before)];

      expect(await mine(BigEventsTestApp(api, userId: null)), isEmpty);
      expect(api.mineCalls, 0);
    });

    test('lists my big events, leaving out hidden ones', () async {
      api.mine = [
        _summary(_slug, BigEventPhase.before),
        _summary('draft', BigEventPhase.hidden),
        _summary('fadder', BigEventPhase.during),
      ];

      expect(await mine(BigEventsTestApp(api)), [
        _summary(_slug, BigEventPhase.before),
        _summary('fadder', BigEventPhase.during),
      ]);
    });

    test('lists my big events in the app language', () async {
      api.mine = [_summary(_slug, BigEventPhase.before)];
      final app = BigEventsTestApp(api);
      await mine(app);
      expect(api.mineLocales, ['no']);

      await app.container.read(localeProvider.notifier).setLocale('en');
      await mine(app);
      expect(api.mineLocales, ['no', 'en']);
    });

    test('an error lists no big events, so Home never breaks', () async {
      api.mineFailure = _network;
      expect(await mine(BigEventsTestApp(api)), isEmpty);

      api.mineFailure = StateError('unexpected');
      expect(await mine(BigEventsTestApp(api)), isEmpty);
    });

    test('a failure lists the events saved last time', () async {
      final saved = [_summary(_slug, BigEventPhase.during)];
      api.mine = saved;
      expect(await mine(BigEventsTestApp(api)), saved);

      for (final failure in <Object>[
        _network,
        const BigEventsApiException(BigEventsApiErrorKind.server),
        const BigEventsApiException(BigEventsApiErrorKind.unauthorized),
        const BigEventsApiException(BigEventsApiErrorKind.notDeployed),
        StateError('unexpected'),
      ]) {
        api.mineFailure = failure;
        expect(await mine(BigEventsTestApp(api)), saved, reason: '$failure');
      }

      // Another account never sees them, nor does nobody.
      expect(await mine(BigEventsTestApp(api, userId: null)), isEmpty);
      expect(await mine(BigEventsTestApp(api, userId: 'u2')), isEmpty);
    });

    test('an empty answer is saved as empty', () async {
      api.mine = [_summary(_slug, BigEventPhase.before)];
      await mine(BigEventsTestApp(api));
      api.mine = const [];
      expect(await mine(BigEventsTestApp(api)), isEmpty);

      api.mineFailure = _network;
      expect(await mine(BigEventsTestApp(api)), isEmpty);
    });

    test('a saved countdown counts from today', () async {
      api.mine = [_summary(_slug, BigEventPhase.before)];
      final app = BigEventsTestApp(api);
      // Saved on 20 January, three days to go.
      expect((await mine(app)).single.daysToGo, 3);

      api.mineFailure = _network;
      final offline = BigEventsTestApp(api)
        ..now = DateTime.utc(2027, 1, 22, 12);
      expect((await mine(offline)).single.daysToGo, 2);

      // On the first day, no count: the trip is starting.
      final starting = BigEventsTestApp(api)
        ..now = DateTime.utc(2027, 1, 24, 6);
      expect((await mine(starting)).single.daysToGo, isNull);
    });

    test('a listed event saves its trip for offline', () async {
      api.mine = [
        _summary(_slug, BigEventPhase.before),
        _summary('fadder', BigEventPhase.during),
      ];
      await mine(BigEventsTestApp(api));
      await pumpEventQueue();

      expect(api.viewSlugs, [_slug, 'fadder']);
      expect(api.viewLocales, ['no', 'no']);
      expect(await bigEventViewKeys(), {
        'big_event_view_u1_${_slug}_no',
        'big_event_view_u1_fadder_no',
      });

      // Offline, the trip opens from what Home saved.
      api.viewFailure = _network;
      expect(
        await BigEventsTestApp(api).view(),
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.network,
        ),
      );
    });

    test('saving a trip ahead may fail without harm', () async {
      api
        ..mine = [_summary(_slug, BigEventPhase.before)]
        ..viewFailure = _network;
      expect(await mine(BigEventsTestApp(api)), hasLength(1));
      await pumpEventQueue();
      expect(api.viewCalls, 1);
      expect(await bigEventViewKeys(), isEmpty);
    });
  });

  group('bigEventViewProvider', () {
    test('fetches the view in the app language', () async {
      final app = BigEventsTestApp(api);

      expect(await app.view(), BigEventViewState(view: _view('WG')));
      expect(api.viewLocales, ['no']);
    });

    test('refetches when the language changes', () async {
      final app = BigEventsTestApp(api);
      await app.view();

      await app.container.read(localeProvider.notifier).setLocale('en');
      await app.view();

      expect(api.viewLocales, ['no', 'en']);
    });

    test('signed out asks to sign in without fetching', () async {
      final app = BigEventsTestApp(api, userId: null);

      expect(
        await app.view(),
        const BigEventViewState(error: BigEventsApiErrorKind.unauthorized),
      );
      expect(api.viewCalls, 0);
    });

    test('shows the cached view when offline', () async {
      final app = BigEventsTestApp(api);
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
        await BigEventsTestApp(api).view(),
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
        await BigEventsTestApp(api).view(),
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.server,
        ),
      );

      // Nothing saved: the failure alone.
      SharedPreferences.setMockInitialValues(<String, Object>{});
      api.viewFailure = _network;
      expect(
        await BigEventsTestApp(api).view(),
        const BigEventViewState(error: BigEventsApiErrorKind.network),
      );
    });

    test('offline after a language switch shows the other language', () async {
      final app = BigEventsTestApp(api);
      await app.view();

      api.viewFailure = _network;
      await app.container.read(localeProvider.notifier).setLocale('en');

      expect(
        await app.view(),
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.network,
        ),
      );
      expect(api.viewLocales, ['no', 'en']);
    });

    test('a 401 while signed in keeps the saved trip', () async {
      const unauthorized = BigEventsApiException(
        BigEventsApiErrorKind.unauthorized,
        statusCode: 401,
      );
      final app = BigEventsTestApp(api);
      await app.view();

      api.viewFailure = unauthorized;
      await app.refresh();
      expect(
        app.current,
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.unauthorized,
        ),
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(
        await BigEventsTestApp(api).view(),
        const BigEventViewState(error: BigEventsApiErrorKind.unauthorized),
      );
    });

    test('cache and ticks are per account', () async {
      final app = BigEventsTestApp(api);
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
      expect(await bigEventViewKeys(), isEmpty);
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
      final app = BigEventsTestApp(api);
      await app.view();
      expect(await bigEventViewKeys(), hasLength(3));

      api.viewFailure = const BigEventsApiException(
        BigEventsApiErrorKind.notParticipant,
        statusCode: 403,
      );
      await app.refresh();
      expect(
        app.current,
        const BigEventViewState(error: BigEventsApiErrorKind.notParticipant),
      );
      expect(await bigEventViewKeys(), {'big_event_view_u1_other_no'});

      api.viewFailure = _network;
      await app.refresh();
      expect(
        app.current,
        const BigEventViewState(error: BigEventsApiErrorKind.network),
      );
    });

    test('clears the cache when the trip is over', () async {
      final app = BigEventsTestApp(api);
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
      expect(await bigEventViewKeys(), isEmpty);
    });

    test('an unexpected failure keeps the saved trip', () async {
      final app = BigEventsTestApp(api);
      await app.view();

      // Read as the server's failure.
      api.viewFailure = StateError('unexpected');
      await app.refresh();
      expect(
        app.current,
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.server,
        ),
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(
        await BigEventsTestApp(api).view(),
        const BigEventViewState(error: BigEventsApiErrorKind.server),
      );
    });

    test('a route not deployed yet keeps the saved trip', () async {
      final app = BigEventsTestApp(api);
      await app.view();

      api.viewFailure = const BigEventsApiException(
        BigEventsApiErrorKind.notDeployed,
        statusCode: 404,
      );
      await app.refresh();
      expect(
        app.current,
        BigEventViewState(
          view: _view('WG'),
          cachedAt: _t0,
          error: BigEventsApiErrorKind.notDeployed,
        ),
      );
    });
  });
}
