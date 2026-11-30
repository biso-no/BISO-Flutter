import 'dart:async';

import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_controller.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/member_pass/member_pass_provider.dart';
import 'package:biso/providers/member_pass/scan_display.dart';
import 'package:biso/providers/member_pass/scanner_controller.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/big_events_fakes.dart' show FakeLocale;
import '../../helpers/fake_bus_checkin_api.dart';

const _kariOk = ScanAnswer(
  result: ScanResult.ok,
  name: 'Kari Nordmann',
  onBoard: 47,
  total: 50,
);

void main() {
  const kari = 'v1.kari.1.sig';
  const ola = 'g1.ola.123456';

  late FakeBusCheckinApi api;
  late List<ScanTone> haptics;
  late FixedBusCheckinAccess access;

  final selection = BusCheckinSelection(
    event: testWinterGames,
    bus: testBus2,
    leg: BusCheckinLeg.home,
  );

  setUp(() {
    api = FakeBusCheckinApi()..onScan = (_) => _kariOk;
    haptics = [];
    access = FixedBusCheckinAccess(grantedWinterGames);
  });

  ProviderContainer container(FakeAsync async, {String locale = 'en'}) {
    final c = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        localeProvider.overrideWith(() => FakeLocale(locale)),
        busCheckinApiProvider.overrideWithValue(api),
        busCheckinAccessProvider.overrideWith(() => access),
        busCheckinSelectionProvider.overrideWithValue(selection),
        memberPassClockProvider.overrideWithValue(
          () => async.elapsed.inMilliseconds,
        ),
        scanHapticsProvider.overrideWithValue(haptics.add),
      ],
    );
    addTearDown(c.dispose);
    c.listen(busCheckinControllerProvider, (_, _) {});
    return c;
  }

  BusCheckinController controller(ProviderContainer c) =>
      c.read(busCheckinControllerProvider.notifier);

  BusCheckinDisplay display(ProviderContainer c) =>
      c.read(busCheckinControllerProvider).display;

  test(
    'shows the answer with haptics and the count, then clears after 3 s',
    () {
      fakeAsync((async) {
        final c = container(async);
        controller(c).onDetected(kari);
        expect(display(c), const BusCheckinChecking());
        async.flushMicrotasks();

        expect(
          display(c),
          const BusCheckinResult(
            BusCheckinMessage.ok,
            answer: ScanAnswer(
              result: ScanResult.ok,
              name: 'Kari Nordmann',
              onBoard: 47,
              total: 50,
            ),
          ),
        );
        expect((display(c) as BusCheckinResult).tone, ScanTone.green);
        expect(
          c.read(busCheckinControllerProvider).count,
          const BusCheckinCount(onBoard: 47, total: 50),
        );
        expect(haptics, [ScanTone.green]);
        // The chosen bus and leg go with the trimmed code.
        expect(api.scans, [('wg-2027', 'bus-2', 'home', kari)]);

        async.elapse(const Duration(milliseconds: 2999));
        expect(display(c), isA<BusCheckinResult>());
        async.elapse(const Duration(milliseconds: 1));
        expect(display(c), const BusCheckinIdle());
        // The count stays after the answer clears.
        expect(
          c.read(busCheckinControllerProvider).count,
          const BusCheckinCount(onBoard: 47, total: 50),
        );
      });
    },
  );

  test('scans in the app language', () {
    fakeAsync((async) {
      final c = container(async, locale: 'no');
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(api.locales, ['no']);
    });
  });

  test('the same member within 20 seconds is scanned once', () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      async.elapse(BusCheckinController.resultDuration);

      // A newer code from the same pass, and the same code again.
      controller(c).onDetected('v1.kari.2.sig');
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(api.scans, hasLength(1));
      expect(display(c), const BusCheckinIdle());

      // Someone else is scanned straight away.
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      expect(api.scans.map((scan) => scan.$4), [kari, ola]);
      controller(c).dismiss();

      async.elapse(const Duration(seconds: 21));
      controller(c).onDetected('v1.kari.3.sig');
      async.flushMicrotasks();
      expect(api.scans, hasLength(3));
    });
  });

  test('after an expired pass the same code waits, the reopened pass does '
      'not', () {
    fakeAsync((async) {
      const reopened = 'v1.kari.2.sig';
      api.onScan = (code) => code == kari
          ? const ScanAnswer(
              result: ScanResult.expiredPass,
              onBoard: 46,
              total: 50,
            )
          : _kariOk;
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(
        (display(c) as BusCheckinResult).message,
        BusCheckinMessage.expiredPass,
      );
      async.elapse(BusCheckinController.resultDuration);

      // The expired code again: held, as any answered scan is.
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(api.scans, hasLength(1));

      // Kari opens the pass again: a new code, scanned at once.
      controller(c).onDetected(reopened);
      async.flushMicrotasks();
      expect(api.scans.map((scan) => scan.$4), [kari, reopened]);
      expect((display(c) as BusCheckinResult).message, BusCheckinMessage.ok);
      async.elapse(BusCheckinController.resultDuration);

      // Then Kari is gated as usual.
      controller(c).onDetected('v1.kari.3.sig');
      async.flushMicrotasks();
      expect(api.scans, hasLength(2));
    });
  });

  test('reads while a scan is in flight are ignored', () {
    fakeAsync((async) {
      final pending = Completer<ScanAnswer>();
      api.onScan = (_) => pending.future;
      final c = container(async);
      controller(c).onDetected(kari);
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      expect(api.scans, hasLength(1));
      pending.complete(
        const ScanAnswer(result: ScanResult.ok, onBoard: 1, total: 2),
      );
      async.flushMicrotasks();
    });
  });

  test('a tap clears the answer early', () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      controller(c).dismiss();
      expect(display(c), const BusCheckinIdle());
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      expect(api.scans, hasLength(2));
    });
  });

  test('an overlong read is an invalid pass, without a request', () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected('x' * 257);
      async.flushMicrotasks();
      expect(api.scans, isEmpty);
      expect(display(c), const BusCheckinResult(BusCheckinMessage.invalidPass));
      expect(haptics, [ScanTone.red]);
    });
  });

  test('a padded code is sent trimmed, and a blank read does nothing', () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected('  \n ');
      async.flushMicrotasks();
      expect(api.scans, isEmpty);
      expect(display(c), const BusCheckinIdle());

      controller(c).onDetected('  $kari  ');
      async.flushMicrotasks();
      expect(api.scans.single.$4, kari);
    });
  });

  test('each server answer has its tone', () {
    const tones = {
      ScanResult.ok: (BusCheckinMessage.ok, ScanTone.green),
      ScanResult.already: (BusCheckinMessage.already, ScanTone.amber),
      ScanResult.wrongBus: (BusCheckinMessage.wrongBus, ScanTone.red),
      ScanResult.noBus: (BusCheckinMessage.noBus, ScanTone.red),
      ScanResult.invalidPass: (BusCheckinMessage.invalidPass, ScanTone.red),
      ScanResult.expiredPass: (BusCheckinMessage.expiredPass, ScanTone.orange),
      ScanResult.notOnList: (BusCheckinMessage.notOnList, ScanTone.grey),
    };
    expect(tones.keys, unorderedEquals(ScanResult.values));
    fakeAsync((async) {
      final c = container(async);
      var member = 0;
      tones.forEach((result, expected) {
        api.onScan = (_) => ScanAnswer(result: result, onBoard: 1, total: 2);
        controller(c).onDetected('v1.member-${member++}.1.sig');
        async.flushMicrotasks();
        final shown = display(c) as BusCheckinResult;
        expect((shown.message, shown.tone), expected, reason: '$result');
        controller(c).dismiss();
      });
      expect(haptics, [for (final (_, tone) in tones.values) tone]);
    });
  });

  test('errors without an answer are grey and keep the count', () {
    const errors = {
      BusCheckinErrorKind.network: BusCheckinMessage.noConnection,
      BusCheckinErrorKind.rateLimited: BusCheckinMessage.rateLimited,
      BusCheckinErrorKind.server: BusCheckinMessage.failed,
      BusCheckinErrorKind.notOnBus: BusCheckinMessage.failed,
    };
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      controller(c).dismiss();
      var member = 0;
      errors.forEach((kind, message) {
        api.onScan = (_) => throw BusCheckinException(kind);
        controller(c).onDetected('v1.member-${member++}.1.sig');
        async.flushMicrotasks();
        expect(display(c), BusCheckinResult(message), reason: '$kind');
        expect((display(c) as BusCheckinResult).tone, ScanTone.grey);
        controller(c).dismiss();
      });
      expect(
        c.read(busCheckinControllerProvider).count,
        const BusCheckinCount(onBoard: 47, total: 50),
      );
    });
  });

  test('a refused body is an invalid pass', () {
    fakeAsync((async) {
      api.onScan = (_) =>
          throw const BusCheckinException(BusCheckinErrorKind.invalid);
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(display(c), const BusCheckinResult(BusCheckinMessage.invalidPass));
    });
  });

  test('a pass the server could not answer for can be tried again at once', () {
    fakeAsync((async) {
      api.onScan = (_) =>
          throw const BusCheckinException(BusCheckinErrorKind.network);
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(
        display(c),
        const BusCheckinResult(BusCheckinMessage.noConnection),
      );
      async.elapse(BusCheckinController.resultDuration);

      api.onScan = (_) =>
          const ScanAnswer(result: ScanResult.ok, onBoard: 48, total: 50);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(api.scans, hasLength(2));
      expect(display(c), isA<BusCheckinResult>());
    });
  });

  test("an answered member stays gated after someone else's failed scan", () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      controller(c).dismiss();

      api.onScan = (_) =>
          throw const BusCheckinException(BusCheckinErrorKind.network);
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      controller(c).dismiss();

      api.onScan = (_) => _kariOk;
      // Kari was answered a moment ago: still held for 20 s.
      controller(c).onDetected('v1.kari.2.sig');
      async.flushMicrotasks();
      expect(api.scans.map((scan) => scan.$4), [kari, ola]);
      // Ola's scan got no answer, so Ola can try again at once.
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      expect(api.scans.map((scan) => scan.$4), [kari, ola, ola]);
    });
  });

  test("the bus list's count fills an empty count only", () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).seedCount(const BusCheckinCount(onBoard: 46, total: 50));
      expect(
        c.read(busCheckinControllerProvider).count,
        const BusCheckinCount(onBoard: 46, total: 50),
      );

      controller(c).onDetected(kari);
      async.flushMicrotasks();
      // A list that loaded before this answer must not take it back.
      controller(c).seedCount(const BusCheckinCount(onBoard: 46, total: 50));
      expect(
        c.read(busCheckinControllerProvider).count,
        const BusCheckinCount(onBoard: 47, total: 50),
      );
    });
  });

  test('once leaving, reads are ignored and the answer stays', () {
    fakeAsync((async) {
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      controller(c).leave();
      // No clearing timer: the camera stays off while the screen goes.
      async.elapse(const Duration(seconds: 10));
      expect(display(c), isA<BusCheckinResult>());

      controller(c).dismiss();
      controller(c).onDetected(ola);
      async.flushMicrotasks();
      expect(api.scans, hasLength(1));
    });
  });

  test('a 403 or 404 closes for no access and re-checks access', () {
    for (final kind in [
      BusCheckinErrorKind.noAccess,
      BusCheckinErrorKind.notFound,
    ]) {
      fakeAsync((async) {
        access = FixedBusCheckinAccess(grantedWinterGames);
        api = FakeBusCheckinApi()
          ..onScan = (_) => throw BusCheckinException(kind);
        final c = container(async);
        controller(c).onDetected(kari);
        async.flushMicrotasks();
        expect(
          display(c),
          const BusCheckinClosed(BusCheckinCloseReason.noAccess),
          reason: '$kind',
        );
        expect(access.forcedCalls, [true]);

        // Nothing more is scanned, and nothing clears the state.
        controller(c).onDetected(ola);
        controller(c).dismiss();
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();
        expect(api.scans, hasLength(1));
        expect(
          display(c),
          const BusCheckinClosed(BusCheckinCloseReason.noAccess),
        );
      });
    }
  });

  test('a 503 closes as not ready', () {
    fakeAsync((async) {
      api.onScan = (_) =>
          throw const BusCheckinException(BusCheckinErrorKind.notConfigured);
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(
        display(c),
        const BusCheckinClosed(BusCheckinCloseReason.notReady),
      );
    });
  });

  test('a 401 re-checks access and never closes', () {
    fakeAsync((async) {
      api.onScan = (_) =>
          throw const BusCheckinException(BusCheckinErrorKind.unauthorized);
      final c = container(async);
      controller(c).onDetected(kari);
      async.flushMicrotasks();
      expect(display(c), const BusCheckinResult(BusCheckinMessage.failed));
      expect(access.forcedCalls, [true]);
      async.elapse(BusCheckinController.resultDuration);
      expect(display(c), const BusCheckinIdle());
    });
  });

  test('without a chosen bus nothing is scanned', () {
    fakeAsync((async) {
      final c = ProviderContainer(
        retry: noAutomaticRetry,
        overrides: [
          busCheckinApiProvider.overrideWithValue(api),
          busCheckinSelectionProvider.overrideWithValue(null),
          memberPassClockProvider.overrideWithValue(() => 0),
          scanHapticsProvider.overrideWithValue(haptics.add),
        ],
      );
      addTearDown(c.dispose);
      c.listen(busCheckinControllerProvider, (_, _) {});
      c.read(busCheckinControllerProvider.notifier).onDetected(kari);
      async.flushMicrotasks();
      expect(api.scans, isEmpty);
      expect(
        c.read(busCheckinControllerProvider).display,
        const BusCheckinIdle(),
      );
    });
  });
}
