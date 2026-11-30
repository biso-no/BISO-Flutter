import 'dart:convert';

import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/big_events_fakes.dart' show FakeLocale;
import '../../helpers/fake_bus_checkin_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBusCheckinApi api;
  late DateTime now;

  setUp(() {
    api = FakeBusCheckinApi();
    now = testOutDay;
    SharedPreferences.setMockInitialValues({});
  });

  ProviderContainer container({String? userId = 'u1', String? locale}) {
    final c = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        busCheckinApiProvider.overrideWithValue(api),
        busCheckinClockProvider.overrideWithValue(() => now),
        busCheckinUserIdProvider.overrideWithValue(userId),
        if (locale != null)
          localeProvider.overrideWith(() => FakeLocale(locale)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  group('access', () {
    test('events from the server grant access', () async {
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      expect(await c.read(busCheckinAccessProvider.future), grantedWinterGames);
    });

    test(
      'maps each refusal; a 401 is a failed check, never signed out',
      () async {
        for (final (kind, expected) in [
          (BusCheckinErrorKind.noAccess, const BusCheckinDenied()),
          (BusCheckinErrorKind.notFound, const BusCheckinDenied()),
          (BusCheckinErrorKind.notConfigured, const BusCheckinNotConfigured()),
          (BusCheckinErrorKind.unauthorized, const BusCheckinCheckFailed()),
          (BusCheckinErrorKind.network, const BusCheckinCheckFailed()),
          (BusCheckinErrorKind.rateLimited, const BusCheckinCheckFailed()),
          (BusCheckinErrorKind.server, const BusCheckinCheckFailed()),
        ]) {
          api.onFetchAccess = () => throw BusCheckinException(kind);
          final c = container();
          expect(
            await c.read(busCheckinAccessProvider.future),
            expected,
            reason: kind.name,
          );
        }
      },
    );

    test('asks in the app language', () async {
      api.onFetchAccess = () => [testWinterGames];
      await container(locale: 'no').read(busCheckinAccessProvider.future);
      await container(locale: 'en').read(busCheckinAccessProvider.future);
      expect(api.locales, ['no', 'en']);
    });

    test('an empty list is no access', () async {
      api.onFetchAccess = () => const [];
      final c = container();
      expect(
        await c.read(busCheckinAccessProvider.future),
        const BusCheckinDenied(),
      );
    });

    test('without a user it is signed out and asks nobody', () async {
      final c = container(userId: null);
      expect(
        await c.read(busCheckinAccessProvider.future),
        const BusCheckinSignedOut(),
      );
      expect(api.accessCalls, 0);
    });

    test('a recent answer is reused for five minutes', () async {
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      await c.read(busCheckinAccessProvider.future);

      now = now.add(const Duration(minutes: 4, seconds: 59));
      await c.read(busCheckinAccessProvider.notifier).ensureFresh();
      expect(api.accessCalls, 1);

      now = now.add(const Duration(seconds: 1));
      await c.read(busCheckinAccessProvider.notifier).ensureFresh();
      expect(api.accessCalls, 2);
    });

    test('force asks again and keeps the old answer while it does', () async {
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      await c.read(busCheckinAccessProvider.future);

      api.onFetchAccess = () =>
          throw const BusCheckinException(BusCheckinErrorKind.noAccess);
      final refresh = c
          .read(busCheckinAccessProvider.notifier)
          .ensureFresh(force: true);
      expect(c.read(busCheckinAccessProvider).value, grantedWinterGames);
      await refresh;
      expect(api.accessCalls, 2);
      expect(c.read(busCheckinAccessProvider).value, const BusCheckinDenied());
    });

    test('a grant survives a check that could not be made', () async {
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      await c.read(busCheckinAccessProvider.future);

      api.onFetchAccess = () =>
          throw const BusCheckinException(BusCheckinErrorKind.network);
      await c.read(busCheckinAccessProvider.notifier).ensureFresh(force: true);
      expect(c.read(busCheckinAccessProvider).value, grantedWinterGames);

      // Not fresh: the next call asks again at once.
      api.onFetchAccess = () => [testWinterGames, testSummerCamp];
      await c.read(busCheckinAccessProvider.notifier).ensureFresh();
      expect(api.accessCalls, 3);
      expect(
        c.read(busCheckinAccessProvider).value,
        BusCheckinGranted([testWinterGames, testSummerCamp]),
      );
    });

    test('not configured is asked again on the next check', () async {
      api.onFetchAccess = () => throw const BusCheckinException(
        BusCheckinErrorKind.notConfigured,
        statusCode: 503,
      );
      final c = container();
      expect(
        await c.read(busCheckinAccessProvider.future),
        const BusCheckinNotConfigured(),
      );

      // Explore opening again, a minute later: not fresh, so asked again.
      now = now.add(const Duration(minutes: 1));
      api.onFetchAccess = () => [testWinterGames];
      await c.read(busCheckinAccessProvider.notifier).ensureFresh();
      expect(api.accessCalls, 2);
      expect(c.read(busCheckinAccessProvider).value, grantedWinterGames);
    });

    test('coming back to the app re-checks a stale answer', () async {
      final binding = TestWidgetsFlutterBinding.instance;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      final sub = c.listen(busCheckinAccessProvider, (_, _) {});
      addTearDown(sub.close);
      await c.read(busCheckinAccessProvider.future);

      now = now.add(const Duration(minutes: 6));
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
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(api.accessCalls, 2);
    });
  });

  group('leg', () {
    BusCheckinEvent eventWith(List<BusCheckinBus> buses) => BusCheckinEvent(
      slug: 'wg-2027',
      name: 'Winter Games 2027',
      legs: const ['out', 'home'],
      buses: buses,
    );

    test('home on the home departure\'s Oslo day, otherwise out', () {
      final event = eventWith([testBus2]);
      expect(defaultBusCheckinLeg(event, testOutDay), BusCheckinLeg.out);
      expect(defaultBusCheckinLeg(event, testHomeDay), BusCheckinLeg.home);
      // 00:30 in Oslo on the home day is still 26 January in UTC.
      expect(
        defaultBusCheckinLeg(event, DateTime.utc(2027, 1, 26, 23, 30)),
        BusCheckinLeg.home,
      );
      // 23:30 in Oslo the night before.
      expect(
        defaultBusCheckinLeg(event, DateTime.utc(2027, 1, 26, 22, 30)),
        BusCheckinLeg.out,
      );
      expect(
        defaultBusCheckinLeg(
          eventWith(const [BusCheckinBus(id: 'x', name: 'No times')]),
          testHomeDay,
        ),
        BusCheckinLeg.out,
      );
    });

    test('is per event: home once any of its buses goes home today', () {
      final late = BusCheckinBus(
        id: 'bus-late',
        name: 'Buss 9',
        outDepartsAt: testBus2.outDepartsAt,
        homeDepartsAt: DateTime.utc(2027, 1, 28, 11),
      );
      final event = eventWith([testBus2, late]);
      expect(defaultBusCheckinLeg(event, testHomeDay), BusCheckinLeg.home);

      // A remembered "out" on the late bus, from the way out, is no longer
      // the day's leg: the choose screen shows Home for this event today.
      final outOnSunday = BusCheckinChoice(
        slug: 'wg-2027',
        busId: 'bus-late',
        leg: BusCheckinLeg.out,
        day: DateTime.utc(2027, 1, 24),
      );
      expect(
        resolveBusCheckinChoice(outOnSunday, [event], testHomeDay),
        isNull,
      );
      final homeOnSunday = BusCheckinChoice(
        slug: 'wg-2027',
        busId: 'bus-late',
        leg: BusCheckinLeg.home,
        day: DateTime.utc(2027, 1, 24),
      );
      expect(
        resolveBusCheckinChoice(homeOnSunday, [event], testHomeDay),
        BusCheckinSelection(event: event, bus: late, leg: BusCheckinLeg.home),
      );
    });
  });

  group('choice', () {
    test('is saved per account and read back', () async {
      final first = container();
      await first.read(busCheckinChoiceProvider.future);
      await first
          .read(busCheckinChoiceProvider.notifier)
          .choose(slug: 'wg-2027', busId: 'bus-2', leg: BusCheckinLeg.home);

      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(prefs.getString('bus_checkin_choice_u1')!);
      expect(saved, {
        'slug': 'wg-2027',
        'busId': 'bus-2',
        'leg': 'home',
        'day': '2027-01-24',
      });

      final again = container();
      expect(
        await again.read(busCheckinChoiceProvider.future),
        BusCheckinChoice(
          slug: 'wg-2027',
          busId: 'bus-2',
          leg: BusCheckinLeg.home,
          day: DateTime.utc(2027, 1, 24),
        ),
      );
      final other = container(userId: 'u2');
      expect(await other.read(busCheckinChoiceProvider.future), isNull);
    });

    test('clearing forgets it', () async {
      final c = container();
      await c.read(busCheckinChoiceProvider.future);
      final notifier = c.read(busCheckinChoiceProvider.notifier);
      await notifier.choose(
        slug: 'wg-2027',
        busId: 'bus-2',
        leg: BusCheckinLeg.out,
      );
      await notifier.clear();
      expect(c.read(busCheckinChoiceProvider).value, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('bus_checkin_choice_u1'), isFalse);
    });

    test('an unreadable saved choice reads as none', () async {
      SharedPreferences.setMockInitialValues({
        'bus_checkin_choice_u1': '{"slug":1}',
      });
      final c = container();
      expect(await c.read(busCheckinChoiceProvider.future), isNull);
    });

    test(
      'counts only while its event and bus are in the access list',
      () async {
        final choice = BusCheckinChoice(
          slug: 'wg-2027',
          busId: 'bus-2',
          leg: BusCheckinLeg.out,
          day: DateTime.utc(2027, 1, 24),
        );
        expect(
          resolveBusCheckinChoice(choice, [testWinterGames], testOutDay),
          BusCheckinSelection(
            event: testWinterGames,
            bus: testBus2,
            leg: BusCheckinLeg.out,
          ),
        );
        expect(
          resolveBusCheckinChoice(choice, [testSummerCamp], testOutDay),
          isNull,
        );
        final gone = BusCheckinEvent(
          slug: 'wg-2027',
          name: 'Winter Games 2027',
          legs: const ['out', 'home'],
          buses: [testBus4],
        );
        expect(resolveBusCheckinChoice(choice, [gone], testOutDay), isNull);
      },
    );

    test('a leg chosen on an earlier day must still be the day\'s leg', () {
      final outOnSunday = BusCheckinChoice(
        slug: 'wg-2027',
        busId: 'bus-2',
        leg: BusCheckinLeg.out,
        day: DateTime.utc(2027, 1, 24),
      );
      // Monday: still the way out.
      expect(
        resolveBusCheckinChoice(outOnSunday, [
          testWinterGames,
        ], DateTime.utc(2027, 1, 25, 9)),
        isNotNull,
      );
      // Wednesday is the home day: Sunday's "out" no longer counts.
      expect(
        resolveBusCheckinChoice(outOnSunday, [testWinterGames], testHomeDay),
        isNull,
      );
      // Chosen on the home day itself, a switch to "out" holds.
      final outOnWednesday = BusCheckinChoice(
        slug: 'wg-2027',
        busId: 'bus-2',
        leg: BusCheckinLeg.out,
        day: DateTime.utc(2027, 1, 27),
      );
      expect(
        resolveBusCheckinChoice(outOnWednesday, [testWinterGames], testHomeDay),
        isNotNull,
      );
    });

    test('the selection follows access and the saved choice', () async {
      api.onFetchAccess = () => [testWinterGames];
      final c = container();
      await c.read(busCheckinAccessProvider.future);
      await c.read(busCheckinChoiceProvider.future);
      expect(c.read(busCheckinSelectionProvider), isNull);

      await c
          .read(busCheckinChoiceProvider.notifier)
          .choose(slug: 'wg-2027', busId: 'bus-4', leg: BusCheckinLeg.out);
      expect(
        c.read(busCheckinSelectionProvider),
        BusCheckinSelection(
          event: testWinterGames,
          bus: testBus4,
          leg: BusCheckinLeg.out,
        ),
      );

      api.onFetchAccess = () =>
          throw const BusCheckinException(BusCheckinErrorKind.noAccess);
      await c.read(busCheckinAccessProvider.notifier).ensureFresh(force: true);
      expect(c.read(busCheckinSelectionProvider), isNull);
    });
  });
}
