import 'package:biso/data/services/big_event_cache.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/big_events_fakes.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBigEventsApi api;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = FakeBigEventsApi()..view = bigEventView('WG');
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
  });

  void background() {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
  }

  void foreground() {
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
  }

  Future<void> save(String name) => BigEventCache().write(
    'u1',
    bigEventSlug,
    'no',
    bigEventView(name),
    savedAt: bigEventsT0,
  );

  test('refreshes on resume and every five minutes', () {
    fakeAsync((async) {
      final app = BigEventsTestApp(api);
      final watching = app.container.listen(
        bigEventViewProvider(bigEventSlug),
        (_, _) {},
      );
      async.flushMicrotasks();
      expect(api.viewCalls, 1);

      async.elapse(const Duration(minutes: 4, seconds: 59));
      expect(api.viewCalls, 1);
      async.elapse(const Duration(seconds: 1));
      expect(api.viewCalls, 2);
      expect(app.current, BigEventViewState(view: bigEventView('WG')));
      async.elapse(const Duration(minutes: 5));
      expect(api.viewCalls, 3);

      background();
      foreground();
      async.flushMicrotasks();
      expect(api.viewCalls, 4);

      // Closed: no more fetches.
      watching.close();
      async.elapse(const Duration(minutes: 20));
      background();
      foreground();
      async.flushMicrotasks();
      expect(api.viewCalls, 4);
    });
  });

  test('the five-minute tick waits for the app to be in front', () {
    fakeAsync((async) {
      final app = BigEventsTestApp(api);
      app.watch();
      async.flushMicrotasks();
      expect(api.viewCalls, 1);

      background();
      async.elapse(const Duration(minutes: 15));
      expect(api.viewCalls, 1);

      foreground();
      async.flushMicrotasks();
      expect(api.viewCalls, 2);
    });
  });

  test('keeps refreshing after an unexpected failure', () {
    fakeAsync((async) {
      save('Saved');
      async.flushMicrotasks();
      api.viewFailure = StateError('unexpected');
      final app = BigEventsTestApp(api);
      app.watch();
      async.flushMicrotasks();
      expect(api.viewCalls, 1);
      expect(app.current?.view, bigEventView('Saved'));

      api.viewFailure = null;
      async.elapse(bigEventRefreshEvery);
      expect(api.viewCalls, 2);
      expect(app.current, BigEventViewState(view: bigEventView('WG')));
    });
  });

  test('shows the saved trip at once while it fetches', () async {
    await save('Saved');
    api
      ..hold = true
      ..view = bigEventView('Fresh');
    final app = BigEventsTestApp(api);
    app.watch();

    expect(
      await app.container.read(bigEventViewProvider(bigEventSlug).future),
      BigEventViewState(
        view: bigEventView('Saved'),
        cachedAt: bigEventsT0,
        refreshing: true,
      ),
    );

    app.now = bigEventsT0.add(const Duration(hours: 1));
    api.held.single.complete();
    await pumpEventQueue();
    expect(app.current, BigEventViewState(view: bigEventView('Fresh')));
    final saved = await BigEventCache().read('u1', bigEventSlug, 'no');
    expect(saved?.view, bigEventView('Fresh'));
    expect(saved?.savedAt, bigEventsT0.add(const Duration(hours: 1)));
  });

  test('a saved trip stays when the fetch behind it fails', () async {
    await save('Saved');
    api.hold = true;
    final app = BigEventsTestApp(api);
    app.watch();
    await pumpEventQueue();
    expect(app.current?.refreshing, isTrue);

    api.viewFailure = bigEventsNetworkFailure;
    api.held.single.complete();
    await pumpEventQueue();

    expect(
      app.current,
      BigEventViewState(
        view: bigEventView('Saved'),
        cachedAt: bigEventsT0,
        error: BigEventsApiErrorKind.network,
      ),
    );
  });

  test('a refresh keeps the fresh trip on screen, not the saved one', () async {
    final app = BigEventsTestApp(api);
    await app.view();

    api.hold = true;
    final refreshed = app.refresh();
    await pumpEventQueue();
    expect(app.async.isRefreshing, isTrue);
    expect(app.current, BigEventViewState(view: bigEventView('WG')));

    api.held.single.complete();
    await refreshed;
    expect(app.current, BigEventViewState(view: bigEventView('WG')));
  });

  test('a fetch that ends after the account changed is never saved', () async {
    api.hold = true;
    final app = BigEventsTestApp(api);
    app.watch();
    await pumpEventQueue();
    expect(api.held, hasLength(1));

    app.signIn('u2');
    app.async;
    await pumpEventQueue();
    expect(api.held, hasLength(2));

    api.held.first.complete();
    await pumpEventQueue();
    expect(
      await bigEventViewKeys(),
      isNot(contains(startsWith('big_event_view_u1_'))),
    );
    expect(app.current?.view, isNull);

    api.viewFailure = bigEventsNetworkFailure;
    api.held.last.complete();
    await pumpEventQueue();
    expect(
      app.current,
      const BigEventViewState(error: BigEventsApiErrorKind.network),
    );
    expect(await bigEventViewKeys(), isEmpty);
  });
}
