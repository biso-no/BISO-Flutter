import 'dart:convert';

import 'package:biso/core/theme/premium_theme.dart';
import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:biso/data/services/scanner_camera.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_route.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_scanner_screen.dart';
import 'package:biso/presentation/widgets/bus_checkin/checkin_result_overlay.dart';
import 'package:biso/presentation/widgets/member_pass/pass_colors.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_controller.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/member_pass/member_pass_provider.dart';
import 'package:biso/providers/member_pass/scan_display.dart';
import 'package:biso/providers/member_pass/scanner_controller.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_bus_checkin_api.dart';
import '../../../helpers/fake_member_pass_api.dart' show FakeScannerCamera;

/// Access a test can take away mid-shift, as a re-check would.
class _Access extends FixedBusCheckinAccess {
  _Access(super.value);

  void set(BusCheckinAccessState next) => state = AsyncData(next);
}

const _kari = ScanAnswer(
  result: ScanResult.ok,
  name: 'Kari Nordmann',
  onBoard: 47,
  total: 50,
);

void main() {
  late FakeBusCheckinApi api;
  late FakeScannerCamera camera;
  late int camerasMade;
  late _Access access;
  late List<ScanTone> haptics;
  late int nowMs;
  late GoRouter router;
  var member = 0;

  void remember(String leg) => SharedPreferences.setMockInitialValues({
    'bus_checkin_choice_u1': jsonEncode({
      'slug': 'wg-2027',
      'busId': 'bus-2',
      'leg': leg,
      'day': '2027-01-24',
    }),
  });

  setUp(() {
    remember('out');
    api = FakeBusCheckinApi()..onScan = (_) => _kari;
    camera = FakeScannerCamera();
    camerasMade = 0;
    haptics = [];
    nowMs = 0;
    member = 0;
  });

  Future<void> pumpScanner(
    WidgetTester tester, {
    bool granted = true,
    double textScale = 1,
    Locale? locale,
  }) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    router = GoRouter(
      initialLocation: busCheckinScanPath,
      routes: [
        GoRoute(
          path: busCheckinPath,
          builder: (_, _) => const Scaffold(body: Text('Buses')),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (_, _) => const BusCheckinScannerScreen(),
            ),
            GoRoute(
              path: 'list',
              builder: (_, _) => const Scaffold(body: Text('Bus list')),
            ),
          ],
        ),
        GoRoute(
          path: '/explore',
          builder: (_, _) => const Scaffold(body: Text('Explore')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: [
          busCheckinApiProvider.overrideWithValue(api),
          busCheckinAccessProvider.overrideWith(
            () => access = _Access(
              granted ? grantedWinterGames : const BusCheckinDenied(),
            ),
          ),
          busCheckinClockProvider.overrideWithValue(() => testOutDay),
          busCheckinUserIdProvider.overrideWithValue('u1'),
          memberPassClockProvider.overrideWithValue(() => nowMs),
          scanHapticsProvider.overrideWithValue(haptics.add),
          scannerCameraFactoryProvider.overrideWithValue(() {
            camerasMade++;
            return camera;
          }),
        ],
        child: MaterialApp.router(
          theme: PremiumTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 47, bottom: 34),
              viewPadding: const EdgeInsets.only(top: 47, bottom: 34),
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A new member's pass, so the 20 s window never hides a scan.
  Future<void> scanSomeone(WidgetTester tester) async {
    camera.read('v1.member-${member++}.1.sig');
    await tester.pump();
    await tester.pump();
  }

  Future<void> dismiss(WidgetTester tester) async {
    await tester.tap(find.byType(CheckinResultOverlay));
    await tester.pump();
  }

  Color overlayColor(WidgetTester tester) => tester
      .widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(CheckinResultOverlay),
              matching: find.byType(ColoredBox),
            )
            .first,
      )
      .color;

  testWidgets('each result shows its sentence and tone', (tester) async {
    await pumpScanner(tester);
    final cases = <(ScanAnswer, String, ScanTone)>[
      (_kari, 'Kari Nordmann · Buss 2 ✓', ScanTone.green),
      (
        const ScanAnswer(
          result: ScanResult.already,
          name: 'Kari Nordmann',
          onBoard: 47,
          total: 50,
        ),
        'Kari Nordmann is already on board',
        ScanTone.amber,
      ),
      (
        const ScanAnswer(
          result: ScanResult.wrongBus,
          name: 'Kari',
          busName: 'Buss 4',
          onBoard: 47,
          total: 50,
        ),
        'Wrong bus. Kari should be on Buss 4',
        ScanTone.red,
      ),
      (
        const ScanAnswer(
          result: ScanResult.noBus,
          name: 'Kari',
          onBoard: 47,
          total: 50,
        ),
        'Kari has no seat on a bus',
        ScanTone.red,
      ),
      (
        const ScanAnswer(result: ScanResult.notOnList, onBoard: 47, total: 50),
        'Not on the participant list',
        ScanTone.grey,
      ),
      (
        const ScanAnswer(
          result: ScanResult.invalidPass,
          onBoard: 47,
          total: 50,
        ),
        'Invalid member pass',
        ScanTone.red,
      ),
      (
        const ScanAnswer(
          result: ScanResult.expiredPass,
          onBoard: 47,
          total: 50,
        ),
        'Member pass expired, ask them to open it again',
        ScanTone.orange,
      ),
    ];
    for (final (answer, sentence, tone) in cases) {
      api.onScan = (_) => answer;
      await scanSomeone(tester);
      expect(find.text(sentence), findsOneWidget, reason: sentence);
      expect(overlayColor(tester), PassColors.scanTone(tone), reason: sentence);
      expect(find.text('Tap to continue'), findsOneWidget);
      await dismiss(tester);
      expect(find.text(sentence), findsNothing);
    }
    expect(haptics, [for (final (_, _, tone) in cases) tone]);
  });

  testWidgets('the answers read the same in Norwegian', (tester) async {
    await pumpScanner(tester, locale: const Locale('no'));
    final cases = <(ScanAnswer, String)>[
      (_kari, 'Kari Nordmann · Buss 2 ✓'),
      (
        const ScanAnswer(
          result: ScanResult.already,
          name: 'Kari Nordmann',
          onBoard: 47,
          total: 50,
        ),
        'Kari Nordmann er allerede om bord',
      ),
      (
        const ScanAnswer(
          result: ScanResult.wrongBus,
          name: 'Kari',
          busName: 'Buss 4',
          onBoard: 47,
          total: 50,
        ),
        'Feil buss. Kari skal med Buss 4',
      ),
      (
        const ScanAnswer(
          result: ScanResult.noBus,
          name: 'Kari',
          onBoard: 47,
          total: 50,
        ),
        'Kari har ingen bussplass',
      ),
      (
        const ScanAnswer(result: ScanResult.notOnList, onBoard: 47, total: 50),
        'Står ikke på deltakerlisten',
      ),
      (
        const ScanAnswer(
          result: ScanResult.invalidPass,
          onBoard: 47,
          total: 50,
        ),
        'Ugyldig medlemsbevis',
      ),
      (
        const ScanAnswer(
          result: ScanResult.expiredPass,
          onBoard: 47,
          total: 50,
        ),
        'Medlemsbeviset er utløpt – be om å åpne det på nytt',
      ),
    ];
    for (final (answer, sentence) in cases) {
      api.onScan = (_) => answer;
      await scanSomeone(tester);
      expect(find.text(sentence), findsOneWidget, reason: sentence);
      await dismiss(tester);
    }
  });

  testWidgets('the answer is read out as a live region', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpScanner(tester);
    await scanSomeone(tester);
    expect(
      tester.getSemantics(find.byType(CheckinResultOverlay)),
      isSemantics(
        label: 'Kari Nordmann · Buss 2 ✓',
        isLiveRegion: true,
        hasTapAction: true,
      ),
    );
    await dismiss(tester);
    semantics.dispose();
  });

  testWidgets('the top bar shows the bus and leg, and the way out', (
    tester,
  ) async {
    await pumpScanner(tester);
    expect(find.text('Buss 2 · Out'), findsOneWidget);
    expect(find.text('List'), findsOneWidget);
    expect(find.text('Change bus'), findsOneWidget);
    expect(find.byTooltip('Close'), findsOneWidget);
    expect(find.text('Point the camera at a member pass'), findsOneWidget);
    expect(camerasMade, 1);
  });

  testWidgets('the home leg reads Hjem in Norwegian', (tester) async {
    remember('home');
    await pumpScanner(tester, locale: const Locale('no'));
    expect(find.text('Buss 2 · Hjem'), findsOneWidget);
    expect(find.text('Liste'), findsOneWidget);
    expect(find.text('Bytt buss'), findsOneWidget);
  });

  testWidgets('the count follows each answer', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpScanner(tester);
    // Blank until the server has said how many are on board.
    expect(find.textContaining('/50'), findsNothing);

    await scanSomeone(tester);
    await dismiss(tester);
    expect(find.text('47/50'), findsOneWidget);
    expect(find.bySemanticsLabel('47 of 50 on board'), findsOneWidget);

    api.onScan = (_) => _kari.copyOnBoard(48);
    await scanSomeone(tester);
    await dismiss(tester);
    expect(find.text('48/50'), findsOneWidget);

    // Someone already on board: the count is the server's, unchanged.
    api.onScan = (_) => const ScanAnswer(
      result: ScanResult.already,
      name: 'Kari Nordmann',
      onBoard: 48,
      total: 50,
    );
    await scanSomeone(tester);
    await dismiss(tester);
    expect(find.text('48/50'), findsOneWidget);

    // A scan that failed keeps the last count.
    api.onScan = (_) =>
        throw const BusCheckinException(BusCheckinErrorKind.network);
    await scanSomeone(tester);
    await dismiss(tester);
    expect(find.text('48/50'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('access lost mid-shift closes the scanner', (tester) async {
    await pumpScanner(tester);
    final forcedBefore = access.forcedCalls.length;
    api.onScan = (_) => throw const BusCheckinException(
      BusCheckinErrorKind.noAccess,
      statusCode: 403,
    );
    await scanSomeone(tester);
    await tester.pumpAndSettle();

    expect(find.text('You no longer have access'), findsOneWidget);
    expect(find.byKey(const Key('fake-camera')), findsNothing);
    expect(camera.disposed, isTrue);
    expect(access.forcedCalls.skip(forcedBefore), [true]);
    expect(haptics, [ScanTone.red]);

    await tester.tap(find.widgetWithText(FilledButton, 'Close'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    expect(api.scans, hasLength(1));
  });

  testWidgets('access taken away on a re-check closes the scanner too', (
    tester,
  ) async {
    await pumpScanner(tester);
    access.set(const BusCheckinDenied());
    await tester.pumpAndSettle();
    expect(find.text('You no longer have access'), findsOneWidget);
    expect(camera.disposed, isTrue);
  });

  testWidgets('a bus no longer in the list goes back to the buses', (
    tester,
  ) async {
    await pumpScanner(tester);
    access.set(BusCheckinGranted([testSummerCamp]));
    await tester.pumpAndSettle();
    expect(find.text('Buses'), findsOneWidget);
    expect(find.byType(BusCheckinScannerScreen), findsNothing);
  });

  testWidgets('a server without check-in set up says it is not ready', (
    tester,
  ) async {
    await pumpScanner(tester);
    api.onScan = (_) => throw const BusCheckinException(
      BusCheckinErrorKind.notConfigured,
      statusCode: 503,
    );
    await scanSomeone(tester);
    await tester.pumpAndSettle();
    expect(find.text("Check-in isn't ready"), findsOneWidget);
    expect(camera.disposed, isTrue);
  });

  testWidgets('no connection says so', (tester) async {
    await pumpScanner(tester);
    api.onScan = (_) =>
        throw const BusCheckinException(BusCheckinErrorKind.network);
    await scanSomeone(tester);
    expect(find.text('No connection, try again'), findsOneWidget);
    expect(overlayColor(tester), PassColors.scanTone(ScanTone.grey));
    expect(haptics, [ScanTone.grey]);
    await tester.pump(BusCheckinController.resultDuration);
    await tester.pump();
    expect(find.text('No connection, try again'), findsNothing);
    expect(find.byType(BusCheckinScannerScreen), findsOneWidget);
  });

  testWidgets('rate limited says wait', (tester) async {
    await pumpScanner(tester);
    api.onScan = (_) => throw const BusCheckinException(
      BusCheckinErrorKind.rateLimited,
      statusCode: 429,
    );
    await scanSomeone(tester);
    expect(find.text('A bit too fast, wait a moment'), findsOneWidget);
    expect(overlayColor(tester), PassColors.scanTone(ScanTone.grey));
    await tester.pump(BusCheckinController.resultDuration);
  });

  testWidgets('a 401 says to try again and keeps scanning', (tester) async {
    await pumpScanner(tester);
    final forcedBefore = access.forcedCalls.length;
    api.onScan = (_) => throw const BusCheckinException(
      BusCheckinErrorKind.unauthorized,
      statusCode: 401,
    );
    await scanSomeone(tester);
    expect(find.text("Couldn't check, try again"), findsOneWidget);
    expect(access.forcedCalls.skip(forcedBefore), [true]);
    await dismiss(tester);
    expect(find.byKey(const Key('fake-camera')), findsOneWidget);
  });

  testWidgets('an answer stops the camera and clearing it resumes', (
    tester,
  ) async {
    await pumpScanner(tester);
    await scanSomeone(tester);
    expect(camera.stops, 1);
    await tester.pump(BusCheckinController.resultDuration);
    await tester.pump();
    expect(find.byType(CheckinResultOverlay), findsNothing);
    expect(camera.resumes, 1);
  });

  testWidgets('the camera stops in the background and resumes on return', (
    tester,
  ) async {
    await pumpScanner(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(camera.stops, 1);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(camera.resumes, 1);
  });

  testWidgets('an answer clearing in the background waits for the return', (
    tester,
  ) async {
    await pumpScanner(tester);
    await scanSomeone(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(BusCheckinController.resultDuration);
    expect(camera.resumes, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(camera.resumes, 1);
  });

  testWidgets('List opens the bus list and pauses the camera meanwhile', (
    tester,
  ) async {
    await pumpScanner(tester);
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.text('Bus list'), findsOneWidget);
    expect(camera.stops, 1);

    // A read from the paused camera checks no one in.
    camera.read('v1.member-x.1.sig');
    await tester.pump();
    expect(api.scans, isEmpty);

    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Buss 2 · Out'), findsOneWidget);
    expect(camera.resumes, 1);
  });

  testWidgets('Change bus forgets the bus and shows the buses', (tester) async {
    await pumpScanner(tester);
    await tester.tap(find.text('Change bus'));
    await tester.pumpAndSettle();
    expect(find.text('Buses'), findsOneWidget);
    expect(find.byType(BusCheckinScannerScreen), findsNothing);
    expect(camera.disposed, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('bus_checkin_choice_u1'), isNull);
  });

  testWidgets('close leaves check-in for Explore', (tester) async {
    await pumpScanner(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    expect(camera.disposed, isTrue);
  });

  testWidgets('without access it says so and opens no camera', (tester) async {
    await pumpScanner(tester, granted: false);
    expect(find.text('You no longer have access'), findsOneWidget);
    expect(camerasMade, 0);
  });

  testWidgets('nothing overflows at text scale 2', (tester) async {
    for (final locale in const [Locale('en'), Locale('no')]) {
      await pumpScanner(tester, textScale: 2, locale: locale);
      await scanSomeone(tester);
      await dismiss(tester);
      expect(tester.takeException(), isNull, reason: '$locale top bar');

      api.onScan = (_) => const ScanAnswer(
        result: ScanResult.expiredPass,
        onBoard: 47,
        total: 50,
      );
      await scanSomeone(tester);
      expect(tester.takeException(), isNull, reason: '$locale answer');
      api.onScan = (_) => const ScanAnswer(
        result: ScanResult.wrongBus,
        name: 'Kari-Margrethe Bjørnstad-Fredriksen',
        busName: 'Buss 14 Oslo sentrum',
        onBoard: 47,
        total: 50,
      );
      await dismiss(tester);
      await scanSomeone(tester);
      expect(tester.takeException(), isNull, reason: '$locale long name');
      await dismiss(tester);

      access.set(const BusCheckinDenied());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$locale closed');
      await tester.pumpWidget(const SizedBox());
      api.onScan = (_) => _kari;
      camera = FakeScannerCamera();
    }
  });
}

extension on ScanAnswer {
  ScanAnswer copyOnBoard(int onBoard) => ScanAnswer(
    result: result,
    name: name,
    busName: busName,
    at: at,
    onBoard: onBoard,
    total: total,
  );
}
