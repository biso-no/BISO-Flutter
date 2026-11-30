import 'dart:convert';

import 'package:biso/core/theme/premium_theme.dart';
import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/scanner_camera.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_gate.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_route.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_scanner_screen.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_list_screen.dart';
import 'package:biso/presentation/widgets/biso/biso.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/biso_screen_harness.dart';
import '../../../helpers/fake_bus_checkin_api.dart';
import '../../../helpers/fake_member_pass_api.dart' show FakeScannerCamera;

void main() {
  late FixedBusCheckinAccess access;
  late DateTime now;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = testOutDay;
  });

  List<Override> overrides(BusCheckinAccessState? state) {
    access = FixedBusCheckinAccess(state);
    var first = true;
    return [
      // A new notifier for each pump after the first, as a scope needs.
      busCheckinAccessProvider.overrideWith(() {
        if (!first) access = FixedBusCheckinAccess(state);
        first = false;
        return access;
      }),
      busCheckinClockProvider.overrideWithValue(() => now),
      busCheckinUserIdProvider.overrideWithValue('u1'),
      // The scanner opens over the gate in some of these tests, and fetches
      // its bus's list for the count.
      scannerCameraFactoryProvider.overrideWithValue(FakeScannerCamera.new),
      busCheckinApiProvider.overrideWithValue(
        FakeBusCheckinApi()
          ..onFetchBusList = (_, busId, leg) => BusList(
            busId: busId,
            busName: 'Buss 2',
            leg: leg,
            onBoard: 0,
            total: 0,
            people: const [],
          ),
      ),
    ];
  }

  Future<void> pumpGate(WidgetTester tester, BusCheckinAccessState? state) =>
      pumpBisoScreen(
        tester,
        const BusCheckinGate(),
        overrides: overrides(state),
        inShell: false,
        routed: true,
        extraRoutes: [
          GoRoute(
            path: busCheckinScanPath,
            builder: (_, _) => const Scaffold(body: Text('Scan screen')),
          ),
        ],
      );

  Future<Map<String, Object?>?> savedChoice() async {
    final raw = (await SharedPreferences.getInstance()).getString(
      'bus_checkin_choice_u1',
    );
    return raw == null ? null : jsonDecode(raw) as Map<String, Object?>;
  }

  Future<void> remember(String busId, String leg, String day) async {
    SharedPreferences.setMockInitialValues({
      'bus_checkin_choice_u1': jsonEncode({
        'slug': 'wg-2027',
        'busId': busId,
        'leg': leg,
        'day': day,
      }),
    });
  }

  testWidgets('one event goes straight to its buses', (tester) async {
    await pumpGate(tester, grantedWinterGames);
    expect(find.text('Choose an event'), findsNothing);
    expect(find.text('Winter Games 2027'), findsOneWidget);
    expect(find.text('Buss 2'), findsOneWidget);
    expect(find.text('Buss 4'), findsOneWidget);
    // Each bus shows when it leaves on each leg, in Oslo time.
    expect(
      find.text('Out: Sun, Jan 24 14:00\nHome: Wed, Jan 27 12:00'),
      findsOneWidget,
    );
  });

  testWidgets('several events show a list first', (tester) async {
    await pumpGate(
      tester,
      BusCheckinGranted([testWinterGames, testSummerCamp]),
    );
    expect(find.text('Choose an event'), findsOneWidget);
    expect(find.text('2 buses'), findsOneWidget);
    expect(find.text('Buss 2'), findsNothing);

    await tester.tap(find.text('Winter Games 2027'));
    await tester.pumpAndSettle();
    expect(find.text('Buss 2'), findsOneWidget);
    expect(find.text('Sommerbuss'), findsNothing);

    await tester.tap(find.byType(BisoBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Choose an event'), findsOneWidget);
  });

  testWidgets('the leg defaults to home on the home day', (tester) async {
    now = testHomeDay;
    await pumpGate(tester, grantedWinterGames);
    expect(find.widgetWithText(FilledButton, 'Home'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Out'), findsOneWidget);

    await tester.tap(find.text('Buss 2'));
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsOneWidget);
    expect(await savedChoice(), {
      'slug': 'wg-2027',
      'busId': 'bus-2',
      'leg': 'home',
      'day': '2027-01-27',
    });
  });

  testWidgets('the leg is out on other days, and the helper can switch it', (
    tester,
  ) async {
    await pumpGate(tester, grantedWinterGames);
    expect(find.widgetWithText(FilledButton, 'Out'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(find.widgetWithText(FilledButton, 'Home'), findsOneWidget);

    await tester.tap(find.text('Buss 4'));
    await tester.pumpAndSettle();
    expect((await savedChoice())?['leg'], 'home');
    expect((await savedChoice())?['busId'], 'bus-4');
  });

  testWidgets('the last bus is remembered', (tester) async {
    await pumpGate(tester, grantedWinterGames);
    await tester.tap(find.text('Buss 2'));
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsOneWidget);

    // Opening check-in again goes straight back to that bus.
    await tester.pumpWidget(const SizedBox());
    await pumpGate(tester, grantedWinterGames);
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsOneWidget);
  });

  testWidgets('a remembered bus the helper no longer has is ignored', (
    tester,
  ) async {
    await remember('bus-9', 'out', '2027-01-24');
    await pumpGate(tester, grantedWinterGames);
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsNothing);
    expect(find.text('Buss 2'), findsOneWidget);
  });

  testWidgets('on the home day a bus remembered on the way out asks again', (
    tester,
  ) async {
    await remember('bus-2', 'out', '2027-01-24');
    now = testHomeDay;
    await pumpGate(tester, grantedWinterGames);
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Home'), findsOneWidget);
  });

  testWidgets('back from the scanner shows the buses, not the scanner again', (
    tester,
  ) async {
    await remember('bus-2', 'out', '2027-01-24');
    await pumpGate(tester, grantedWinterGames);
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsOneWidget);

    GoRouter.of(tester.element(find.text('Scan screen'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Scan screen'), findsNothing);
    expect(find.text('Buss 2'), findsOneWidget);
  });

  testWidgets('opening it asks the server again', (tester) async {
    await pumpGate(tester, grantedWinterGames);
    expect(access.forcedCalls, [true]);
  });

  testWidgets('shows a spinner while checking', (tester) async {
    await pumpGate(tester, null);
    expect(find.byType(CupertinoActivityIndicator), findsOneWidget);
    expect(find.text('Buss 2'), findsNothing);
  });

  final messages = {
    'denied': (
      const BusCheckinDenied(),
      "You don't have access to bus check-in",
    ),
    'signed out': (const BusCheckinSignedOut(), 'Sign in to check people in'),
    'not configured': (const BusCheckinNotConfigured(), "Check-in isn't ready"),
    'failed': (const BusCheckinCheckFailed(), "Couldn't check your access"),
  };
  messages.forEach((name, entry) {
    final (state, text) = entry;
    testWidgets('$name shows its message', (tester) async {
      await pumpGate(tester, state);
      expect(find.text(text), findsOneWidget);
      expect(find.byType(BisoPage), findsOneWidget);
    });
  });

  testWidgets('a failed check can be retried', (tester) async {
    await pumpGate(tester, const BusCheckinCheckFailed());
    await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
    expect(access.forcedCalls, [true, true]);
  });

  testWidgets('not ready can be tried again', (tester) async {
    await pumpGate(tester, const BusCheckinNotConfigured());
    await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
    expect(access.forcedCalls, [true, true]);
  });

  testWidgets('builds cleanly in both themes and at large text', (
    tester,
  ) async {
    await expectBuildsCleanly(
      tester,
      () => const BusCheckinGate(),
      overrides: overrides(
        BusCheckinGranted([testWinterGames, testSummerCamp]),
      ),
      inShell: false,
    );
    await expectBuildsCleanly(
      tester,
      () => const BusCheckinGate(),
      overrides: overrides(grantedWinterGames),
      inShell: false,
    );
  });

  testWidgets('a link straight to the scanner opens it once, and back from '
      'it shows the buses', (tester) async {
    await remember('bus-2', 'out', '2027-01-24');
    final router = GoRouter(
      initialLocation: busCheckinScanPath,
      routes: [busCheckinRoute()],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: overrides(grantedWinterGames),
        child: MaterialApp.router(
          theme: PremiumTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byType(BusCheckinScannerScreen, skipOffstage: false),
      findsOneWidget,
    );

    router.pop();
    await tester.pumpAndSettle();
    expect(
      find.byType(BusCheckinScannerScreen, skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Buss 2'), findsOneWidget);
  });

  testWidgets('the routes sit ahead of the tab shell', (tester) async {
    final router = GoRouter(
      initialLocation: busCheckinPath,
      routes: [
        busCheckinRoute(),
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            GoRoute(path: '/explore', builder: (_, _) => const Text('Explore')),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: overrides(const BusCheckinDenied()),
        child: MaterialApp.router(
          theme: PremiumTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BusCheckinGate), findsOneWidget);

    router.go(busCheckinScanPath);
    await tester.pumpAndSettle();
    expect(find.byType(BusCheckinScannerScreen), findsOneWidget);

    router.go(busCheckinListPath);
    await tester.pumpAndSettle();
    expect(find.byType(BusListScreen), findsOneWidget);
  });
}
