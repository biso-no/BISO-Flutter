import 'package:biso/core/theme/biso_page.dart';
import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/presentation/widgets/home/home_big_event_card.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/big_events_fakes.dart';
import '../../../helpers/biso_screen_harness.dart';

BigEventSummary _event(
  String slug,
  BigEventPhase phase, {
  String? name,
  int? daysToGo,
  DateTime? startsAt,
}) => BigEventSummary(
  slug: slug,
  name: name ?? slug,
  phase: phase,
  startsAt: startsAt ?? DateTime.utc(2027, 1, 24, 10),
  endsAt: DateTime.utc(2027, 1, 26, 15),
  daysToGo: daysToGo,
);

final _tripStub = GoRoute(
  path: '/big-events/:slug',
  builder: (_, state) =>
      Scaffold(body: Text('trip ${state.pathParameters['slug']}')),
);

Future<void> _pump(
  WidgetTester tester,
  FakeBigEventsApi api, {
  String? userId = 'u1',
  DateTime? now,
}) => pumpBisoScreen(
  tester,
  const BisoPage(title: 'Hjem', slivers: [HomeBigEventCards()]),
  routed: true,
  locale: const Locale('no'),
  extraRoutes: [_tripStub],
  overrides: [
    bigEventsApiProvider.overrideWithValue(api),
    bigEventsUserIdProvider.overrideWithValue(userId),
    bigEventsClockProvider.overrideWithValue(
      () => now ?? DateTime.utc(2027, 1, 14, 12),
    ),
  ],
);

void main() {
  testWidgets('shows the countdown card for my big event', (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [
        _event('wg', BigEventPhase.before, name: 'Winter Games', daysToGo: 10),
      ];
    await _pump(tester, api);
    expect(find.text('Winter Games · 10 dager igjen'), findsOneWidget);
  });

  testWidgets('shows the day, going home and thanks lines', (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [
        _event('b', BigEventPhase.during, name: 'B'),
        _event('c', BigEventPhase.goingHome, name: 'C'),
        _event('d', BigEventPhase.after, name: 'D'),
      ];
    await _pump(tester, api, now: DateTime.utc(2027, 1, 25, 12));
    expect(find.text('B · Dag 2 av 3'), findsOneWidget);
    expect(find.text('C · På vei hjem i dag'), findsOneWidget);
    expect(find.text('D · Takk for at du var med!'), findsOneWidget);
  });

  testWidgets('shows nothing when signed out or not in one', (tester) async {
    await _pump(tester, FakeBigEventsApi(), userId: null);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.textContaining('igjen'), findsNothing);

    await _pump(tester, FakeBigEventsApi());
    expect(find.textContaining('·'), findsNothing);

    final failing = FakeBigEventsApi()..mineFailure = bigEventsNetworkFailure;
    await _pump(tester, failing);
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('tapping opens the trip', (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [
        _event('wg', BigEventPhase.before, name: 'Winter Games', daysToGo: 10),
      ];
    await _pump(tester, api);
    await tester.tap(find.text('Winter Games · 10 dager igjen'));
    await tester.pumpAndSettle();
    expect(find.text('trip wg'), findsOneWidget);
  });

  testWidgets("hidden events don't show", (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [_event('draft', BigEventPhase.hidden, name: 'Draft')];
    await _pump(tester, api);
    expect(find.textContaining('Draft'), findsNothing);
  });

  testWidgets('fetches again when the app resumes', (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [
        _event('wg', BigEventPhase.before, name: 'Winter Games', daysToGo: 10),
      ];
    await _pump(tester, api);
    expect(api.mineCalls, 1);

    api.mine = [
      _event('wg', BigEventPhase.before, name: 'Winter Games', daysToGo: 9),
    ];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(api.mineCalls, 2);
    expect(find.text('Winter Games · 9 dager igjen'), findsOneWidget);
  });

  testWidgets('one card per event, in date order', (tester) async {
    final api = FakeBigEventsApi()
      ..mine = [
        _event(
          'late',
          BigEventPhase.before,
          name: 'Late',
          daysToGo: 30,
          startsAt: DateTime.utc(2027, 3, 1),
        ),
        _event('early', BigEventPhase.before, name: 'Early', daysToGo: 5),
      ];
    await _pump(tester, api);
    expect(
      tester.getTopLeft(find.textContaining('Early')).dy,
      lessThan(tester.getTopLeft(find.textContaining('Late')).dy),
    );
  });
}
