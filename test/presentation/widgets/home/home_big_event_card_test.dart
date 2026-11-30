import 'package:biso/core/theme/biso_page.dart';
import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/models/campus_model.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/big_events/big_event_screen.dart';
import 'package:biso/presentation/widgets/dynamic_hero_carousel.dart';
import 'package:biso/presentation/widgets/home/home_big_event_card.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

final _campus = CampusModel.fromMap({'id': '3', 'name': 'Trondheim'});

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
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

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
    final seeded = FakeBigEventsApi()
      ..mine = [
        _event('wg', BigEventPhase.before, name: 'Winter Games', daysToGo: 10),
      ];
    await _pump(tester, seeded, userId: null);
    expect(find.byIcon(CupertinoIcons.chevron_right), findsNothing);
    expect(find.textContaining('Winter Games'), findsNothing);
    expect(seeded.mineCalls, 0);

    await _pump(tester, FakeBigEventsApi());
    expect(find.byIcon(CupertinoIcons.chevron_right), findsNothing);

    final failing = FakeBigEventsApi()..mineFailure = bigEventsNetworkFailure;
    await _pump(tester, failing);
    expect(find.byIcon(CupertinoIcons.chevron_right), findsNothing);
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

  testWidgets('offline, the card and the trip open from what was saved', (
    tester,
  ) async {
    final now = DateTime.utc(2027, 1, 14, 12);
    Future<void> home(FakeBigEventsApi api) => pumpBisoScreen(
      tester,
      const BisoPage(title: 'Home', slivers: [HomeBigEventCards()]),
      routed: true,
      locale: const Locale('en'),
      extraRoutes: [
        GoRoute(
          path: '/big-events/:slug',
          builder: (_, state) =>
              BigEventScreen(slug: state.pathParameters['slug']!),
        ),
      ],
      overrides: [
        bigEventsApiProvider.overrideWithValue(api),
        bigEventsUserIdProvider.overrideWithValue('u1'),
        bigEventsClockProvider.overrideWithValue(() => now),
        localeProvider.overrideWith(() => FakeLocale('en')),
      ],
    );

    // Home seen once with coverage: the list and the trip behind it are
    // saved, though the trip was never opened.
    final online = FakeBigEventsApi()
      ..mine = [
        _event(
          bigEventSlug,
          BigEventPhase.before,
          name: 'Winter Games',
          daysToGo: 10,
        ),
      ]
      ..view = bigEventView('Winter Games');
    await home(online);
    expect(online.viewSlugs, [bigEventSlug]);

    // A cold start on the bus.
    await tester.pumpWidget(const SizedBox());
    final offline = FakeBigEventsApi()
      ..mineFailure = bigEventsNetworkFailure
      ..viewFailure = bigEventsNetworkFailure;
    await home(offline);
    expect(offline.mineCalls, 1);
    expect(find.text('Winter Games · 10 days to go'), findsOneWidget);

    await tester.tap(find.text('Winter Games · 10 days to go'));
    await tester.pumpAndSettle();
    expect(offline.viewCalls, 1);
    expect(find.byType(BigEventScreen), findsOneWidget);
    // 12:00 UTC is 13:00 in Oslo.
    expect(find.text('Last updated 13:00'), findsOneWidget);
    expect(find.text('3 days to go', findRichText: true), findsOneWidget);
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

  group('bigEventCardLine', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final start = DateTime.utc(2027, 1, 24, 10);
    String? line(BigEventPhase phase, DateTime now) =>
        bigEventCardLine(_event('x', phase, name: 'WG'), l10n, now);

    test('counts the day, clamped to the trip', () {
      expect(
        line(BigEventPhase.during, DateTime.utc(2027, 1, 24, 12)),
        'WG · Day 1 of 3',
      );
      expect(
        line(BigEventPhase.during, DateTime.utc(2027, 1, 26, 12)),
        'WG · Day 3 of 3',
      );
      expect(
        line(BigEventPhase.during, start.subtract(const Duration(days: 5))),
        'WG · Day 1 of 3',
      );
      expect(
        line(BigEventPhase.during, DateTime.utc(2027, 2, 10)),
        'WG · Day 3 of 3',
      );
    });

    test('says going home and thanks', () {
      expect(line(BigEventPhase.goingHome, start), 'WG · Going home today');
      expect(line(BigEventPhase.after, start), 'WG · Thanks for coming!');
      expect(line(BigEventPhase.hidden, start), isNull);
    });
  });

  group('hero spacing', () {
    Future<double> gap(WidgetTester tester, {required bool withCard}) async {
      final api = FakeBigEventsApi()
        ..mine = withCard
            ? [_event('wg', BigEventPhase.before, name: 'WG', daysToGo: 3)]
            : [];
      await pumpBisoScreen(
        tester,
        Consumer(
          builder: (context, ref, _) => BisoPage(
            title: 'Hjem',
            overImage: true,
            slivers: [
              const HomeBigEventCards(),
              SliverToBoxAdapter(
                child: DynamicHeroCarousel(
                  campus: _campus,
                  showcaseItems: const [],
                  onCampusTap: () {},
                  clearHeader: ref.watch(homeBigEventCardsProvider).isEmpty,
                ),
              ),
            ],
          ),
        ),
        locale: const Locale('no'),
        overrides: [
          bigEventsApiProvider.overrideWithValue(api),
          bigEventsUserIdProvider.overrideWithValue('u1'),
        ],
      );
      final top = tester.getTopLeft(find.text('BISO')).dy;
      if (!withCard) return top;
      return top -
          tester
              .getBottomLeft(
                find
                    .ancestor(
                      of: find.textContaining('WG ·'),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .dy;
    }

    testWidgets('clears the header once, with or without the card', (
      tester,
    ) async {
      final without = await gap(tester, withCard: false);
      // Status bar 47 + header 52 sits under the floating header already.
      expect(without, greaterThan(47));
      final withCard = await gap(tester, withCard: true);
      // Below the card the row is just a row: no second header inset.
      expect(withCard, lessThan(47));
    });
  });
}
