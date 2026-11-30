import 'dart:async';
import 'dart:convert';

import 'package:biso/core/theme/premium_theme.dart';
import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:biso/data/services/scanner_camera.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_route.dart';
import 'package:biso/presentation/widgets/biso/biso.dart' show BisoBackButton;
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_scanner_screen.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_list_screen.dart';
import 'package:biso/presentation/widgets/bus_checkin/scan_states.dart'
    show BusCheckinClosedPage;
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/big_events/big_event_screen_providers.dart';
import 'package:biso/providers/member_pass/scanner_controller.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/big_events_fakes.dart' show FakeLocale;
import '../../../helpers/fake_bus_checkin_api.dart';
import '../../../helpers/fake_member_pass_api.dart' show FakeScannerCamera;

BusListPerson _person(
  String id,
  String name, {
  bool checkedIn = false,
  String? phone,
  DateTime? at,
  BusCheckinMethod? method,
  bool rodeOut = false,
}) => BusListPerson(
  participantId: id,
  name: name,
  checkedIn: checkedIn,
  phone: phone,
  at: at,
  method: method,
  rodeOut: rodeOut,
);

BusList _list(List<BusListPerson> people, {String leg = 'out'}) => BusList(
  busId: 'bus-2',
  busName: 'Buss 2',
  leg: leg,
  departsAt: DateTime.utc(2027, 1, 24, 13),
  onBoard: people.where((p) => p.checkedIn).length,
  total: people.length,
  people: people,
);

void main() {
  late FakeBusCheckinApi api;
  late List<Uri> opened;
  late List<String> locations;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    api = FakeBusCheckinApi();
    opened = [];
    locations = [];
  });

  void remember(String leg) => SharedPreferences.setMockInitialValues({
    'bus_checkin_choice_u1': jsonEncode({
      'slug': 'wg-2027',
      'busId': 'bus-2',
      'leg': leg,
      'day': leg == 'home' ? '2027-01-27' : '2027-01-24',
    }),
  });

  Future<void> pump(
    WidgetTester tester, {
    String leg = 'out',
    double textScale = 1,
    Locale? locale,
    String start = busCheckinListPath,
  }) async {
    remember(leg);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(
          path: busCheckinPath,
          builder: (_, _) => const Scaffold(body: Text('Buses')),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (_, _) => const BusCheckinScannerScreen(),
            ),
            GoRoute(path: 'list', builder: (_, _) => const BusListScreen()),
          ],
        ),
        GoRoute(
          path: '/explore',
          builder: (_, _) {
            locations.add('/explore');
            return const Scaffold(body: Text('Explore'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: [
          busCheckinApiProvider.overrideWithValue(api),
          busCheckinAccessProvider.overrideWith(
            () => FixedBusCheckinAccess(grantedWinterGames),
          ),
          busCheckinClockProvider.overrideWithValue(
            () => leg == 'home' ? testHomeDay : testOutDay,
          ),
          busCheckinUserIdProvider.overrideWithValue('u1'),
          localeProvider.overrideWith(
            () => FakeLocale((locale ?? const Locale('en')).languageCode),
          ),
          scanHapticsProvider.overrideWithValue((_) {}),
          scannerCameraFactoryProvider.overrideWithValue(FakeScannerCamera.new),
          bigEventLinkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: MaterialApp.router(
          theme: PremiumTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale ?? const Locale('en'),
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

  final kari = _person('p1', 'Kari Nordmann', phone: '+47 900 00 000');
  final ola = _person(
    'p2',
    'Ola Hansen',
    checkedIn: true,
    at: DateTime.utc(2027, 1, 24, 13, 2),
    method: BusCheckinMethod.scan,
  );
  final per = _person(
    'p3',
    'Per Olsen',
    checkedIn: true,
    at: DateTime.utc(2027, 1, 24, 13, 5),
    method: BusCheckinMethod.manual,
  );

  testWidgets('missing people come first with call and check in', (
    tester,
  ) async {
    api.onFetchBusList = (_, _, _) => _list([ola, kari, per]);
    await pump(tester);

    expect(find.text('2 of 3 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsOneWidget);
    expect(find.text('On board (2)'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Kari Nordmann')).dy,
      lessThan(tester.getTopLeft(find.text('Ola Hansen')).dy),
    );
    expect(find.text('Check in'), findsOneWidget);
    expect(find.text('Scanned 14:02'), findsOneWidget);
    expect(find.text('Checked in by hand 14:05'), findsOneWidget);
    expect(find.text('Undo'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Call Kari Nordmann'));
    await tester.pump();
    expect(opened, [Uri.parse('tel:+4790000000')]);
    expect(api.busListCalls, [('wg-2027', 'bus-2', 'out')]);
  });

  testWidgets('check in and undo by hand', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    final tickAnswer = Completer<TickAnswer>();
    api.onTick = (id, undo) => tickAnswer.future;
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pump();
    // The row moved and the count rose before the server answered.
    expect(find.text('2 of 2 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsNothing);
    expect(find.text('On board (2)'), findsOneWidget);
    expect(api.ticks, [('wg-2027', 'bus-2', 'out', 'p1', false)]);

    api.onFetchBusList = (_, _, _) => _list([
      _person(
        'p1',
        'Kari Nordmann',
        checkedIn: true,
        at: DateTime.utc(2027, 1, 24, 13, 10),
        method: BusCheckinMethod.manual,
      ),
      ola,
    ]);
    tickAnswer.complete(
      TickAnswer(
        person: _person(
          'p1',
          'Kari Nordmann',
          checkedIn: true,
          at: DateTime.utc(2027, 1, 24, 13, 10),
          method: BusCheckinMethod.manual,
        ),
        onBoard: 2,
        total: 2,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Checked in by hand 14:10'), findsOneWidget);
    expect(api.busListCalls.length, 2);

    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    api.onTick = (id, undo) async =>
        TickAnswer(person: kari, onBoard: 1, total: 2);
    await tester.tap(find.text('Undo').first);
    await tester.pumpAndSettle();
    expect(api.ticks.last, ('wg-2027', 'bus-2', 'out', 'p1', true));
    expect(find.text('1 of 2 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsOneWidget);
  });

  testWidgets('reads and ticks in the app language', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari]);
    api.onTick = (_, _) async => TickAnswer(
      person: _person(
        'p1',
        'Kari Nordmann',
        checkedIn: true,
        at: DateTime.utc(2027, 1, 24, 13, 10),
        method: BusCheckinMethod.manual,
      ),
      onBoard: 1,
      total: 1,
    );
    await pump(tester, locale: const Locale('no'));
    await tester.tap(find.text('Sjekk inn'));
    await tester.pumpAndSettle();
    expect(api.ticks, hasLength(1));
    // The first read, the tick and the read after it.
    expect(api.locales, ['no', 'no', 'no']);
  });

  testWidgets('a failed tick says so and keeps the row', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    api.onTick = (_, _) =>
        throw const BusCheckinException(BusCheckinErrorKind.network);
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't check in Kari Nordmann. Try again."),
      findsOneWidget,
    );
    expect(find.text('Missing (1)'), findsOneWidget);
    expect(find.text('1 of 2 on board'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
  });

  testWidgets('a failed undo says so and keeps the row', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    api.onTick = (_, _) =>
        throw const BusCheckinException(BusCheckinErrorKind.server);
    await pump(tester, locale: const Locale('no'));

    await tester.tap(find.text('Angre'));
    await tester.pumpAndSettle();
    expect(
      find.text('Fikk ikke angret innsjekkingen til Ola Hansen'),
      findsOneWidget,
    );
    expect(find.text('Om bord (1)'), findsOneWidget);
    expect(find.text('1 av 2 om bord'), findsOneWidget);
  });

  testWidgets('a 403 on a tick closes the list', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari]);
    api.onTick = (_, _) =>
        throw const BusCheckinException(BusCheckinErrorKind.noAccess);
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('You no longer have access'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);
    // The same closed page as the scanner's.
    expect(find.byType(BusCheckinClosedPage), findsOneWidget);
  });

  testWidgets('a failed undo says so in English too', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    api.onTick = (_, _) =>
        throw const BusCheckinException(BusCheckinErrorKind.server);
    await pump(tester);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't undo the check-in for Ola Hansen"),
      findsOneWidget,
    );
  });

  testWidgets('Check in and Undo name the person for screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    await pump(tester);
    expect(find.semantics.byLabel('Check in Kari Nordmann'), findsOne);
    expect(
      find.semantics.byLabel('Undo the check-in for Ola Hansen'),
      findsOne,
    );
    await tester.pumpWidget(const SizedBox());

    await pump(tester, locale: const Locale('no'));
    expect(find.semantics.byLabel('Sjekk inn Kari Nordmann'), findsOne);
    expect(
      find.semantics.byLabel('Angre innsjekkingen til Ola Hansen'),
      findsOne,
    );
    semantics.dispose();
  });

  void comeBack(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  testWidgets('coming back to the app refreshes the list', (tester) async {
    var served = _list([kari, ola]);
    api.onFetchBusList = (_, _, _) => served;
    await pump(tester);
    expect(api.busListCalls, hasLength(1));

    served = _list([kari, ola, per]);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(api.busListCalls, hasLength(2));
    expect(find.text('2 of 3 on board'), findsOneWidget);
  });

  testWidgets('coming back while a tick waits refreshes once it is done', (
    tester,
  ) async {
    var served = _list([kari, ola]);
    api.onFetchBusList = (_, _, _) => served;
    final answer = Completer<TickAnswer>();
    api.onTick = (_, _) => answer.future;
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pump();
    comeBack(tester);
    await tester.pumpAndSettle();
    // Held: the server would still say "missing".
    expect(api.busListCalls, hasLength(1));
    expect(find.text('2 of 2 on board'), findsOneWidget);

    final done = _person(
      'p1',
      'Kari Nordmann',
      checkedIn: true,
      at: DateTime.utc(2027, 1, 24, 13, 10),
      method: BusCheckinMethod.manual,
    );
    served = _list([done, ola]);
    answer.complete(TickAnswer(person: done, onBoard: 2, total: 2));
    await tester.pumpAndSettle();
    expect(api.busListCalls, hasLength(2));
    expect(find.text('2 of 2 on board'), findsOneWidget);
  });

  testWidgets('home list flags people who rode out', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([
      _person('p1', 'Kari Nordmann', rodeOut: true),
      _person('p2', 'Ola Hansen'),
    ], leg: 'home');
    await pump(tester, leg: 'home');
    expect(find.text('Rode out'), findsOneWidget);
    expect(api.busListCalls.single.$3, 'home');
  });

  testWidgets('the out list does not flag anyone', (tester) async {
    api.onFetchBusList = (_, _, _) =>
        _list([_person('p1', 'Kari Nordmann', rodeOut: true)]);
    await pump(tester);
    expect(find.text('Rode out'), findsNothing);
  });

  testWidgets('a long on board section starts collapsed', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([
      for (var i = 0; i < 12; i++)
        _person(
          'b$i',
          'Person $i',
          checkedIn: true,
          at: DateTime.utc(2027, 1, 24, 13),
          method: BusCheckinMethod.scan,
        ),
    ]);
    await pump(tester);
    expect(find.text('On board (12)'), findsOneWidget);
    expect(find.text('Person 0'), findsNothing);
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    expect(find.text('Person 0'), findsOneWidget);
  });

  testWidgets('no overflow at large text', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([
      _person(
        'p1',
        'Kari Nordmann-Hansen Albertine Wilhelmsen',
        phone: '+47 900 00 000',
        rodeOut: true,
      ),
      _person(
        'p2',
        'Ola Hansen',
        checkedIn: true,
        at: DateTime.utc(2027, 1, 24, 13, 2),
        method: BusCheckinMethod.manual,
      ),
    ], leg: 'home');
    await pump(tester, leg: 'home', textScale: 2, locale: const Locale('no'));
    expect(tester.takeException(), isNull);
    expect(find.text('Sjekk inn'), findsOneWidget);
  });

  testWidgets('the count follows ticks made on the list', (tester) async {
    var ticked = false;
    api.onFetchBusList = (_, _, _) => _list([
      ticked
          ? _person(
              'p1',
              'Kari Nordmann',
              checkedIn: true,
              at: DateTime.utc(2027, 1, 24, 13, 10),
              method: BusCheckinMethod.manual,
            )
          : kari,
      ola,
    ]);
    api.onTick = (_, _) async {
      ticked = true;
      return TickAnswer(
        person: _person(
          'p1',
          'Kari Nordmann',
          checkedIn: true,
          at: DateTime.utc(2027, 1, 24, 13, 10),
          method: BusCheckinMethod.manual,
        ),
        onBoard: 2,
        total: 2,
      );
    };
    await pump(tester, start: busCheckinScanPath);
    // The bar starts from the list's count (R6).
    expect(find.text('1/2'), findsOneWidget);

    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    // Back to the camera.
    await tester.tap(find.byType(BisoBackButton));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
  });

  testWidgets("a refresh during a pending tick doesn't undo it", (
    tester,
  ) async {
    var served = _list([kari, ola]);
    api.onFetchBusList = (_, _, _) => served;
    final answer = Completer<TickAnswer>();
    api.onTick = (_, _) => answer.future;
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pump();
    // Pull to refresh while the tick waits: the server still says "missing".
    await tester.fling(find.text('Ola Hansen'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 on board'), findsOneWidget);
    expect(api.busListCalls.length, 1);

    final done = _person(
      'p1',
      'Kari Nordmann',
      checkedIn: true,
      at: DateTime.utc(2027, 1, 24, 13, 10),
      method: BusCheckinMethod.manual,
    );
    served = _list([done, ola]);
    answer.complete(TickAnswer(person: done, onBoard: 2, total: 2));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsNothing);
  });

  testWidgets('two ticks at once both land', (tester) async {
    final lara = _person('p4', 'Lara Berg');
    var served = _list([kari, lara, ola]);
    api.onFetchBusList = (_, _, _) => served;
    final answers = <String, Completer<TickAnswer>>{
      'p1': Completer(),
      'p4': Completer(),
    };
    api.onTick = (id, _) => answers[id]!.future;
    await pump(tester);

    await tester.tap(find.text('Check in').first);
    await tester.tap(find.text('Check in').last);
    await tester.pump();
    expect(find.text('3 of 3 on board'), findsOneWidget);

    TickAnswer on(BusListPerson p, int n) => TickAnswer(
      person: _person(
        p.participantId,
        p.name,
        checkedIn: true,
        at: DateTime.utc(2027, 1, 24, 13, 10),
        method: BusCheckinMethod.manual,
      ),
      onBoard: n,
      total: 3,
    );
    final first = on(kari, 2);
    final second = on(lara, 3);
    served = _list([first.person, second.person, ola]);
    answers['p4']!.complete(second);
    answers['p1']!.complete(first);
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsNothing);
  });

  testWidgets('a failed tick after a refresh leaves the right count', (
    tester,
  ) async {
    var served = _list([kari, ola]);
    api.onFetchBusList = (_, _, _) => served;
    final answer = Completer<TickAnswer>();
    api.onTick = (_, _) => answer.future;
    await pump(tester);

    await tester.tap(find.text('Check in'));
    await tester.pump();
    // The server counted someone else on while the tick waited.
    final late = _person(
      'p5',
      'Sen Person',
      checkedIn: true,
      at: DateTime.utc(2027, 1, 24, 13, 8),
      method: BusCheckinMethod.scan,
    );
    served = _list([kari, ola, late]);
    await tester.fling(find.text('Ola Hansen'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    answer.completeError(
      const BusCheckinException(BusCheckinErrorKind.network),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 of 3 on board'), findsOneWidget);
    expect(find.text('Missing (1)'), findsOneWidget);
  });

  testWidgets('a failed refresh under a showing list says so', (tester) async {
    api.onFetchBusList = (_, _, _) => _list([kari, ola]);
    await pump(tester);
    api.onFetchBusList = (_, _, _) =>
        throw const BusCheckinException(BusCheckinErrorKind.network);
    await tester.fling(find.text('Ola Hansen'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('No connection, try again'), findsOneWidget);
    expect(find.text('Kari Nordmann'), findsOneWidget);
  });
}
