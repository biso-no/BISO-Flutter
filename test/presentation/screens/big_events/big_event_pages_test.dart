import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/presentation/screens/big_events/big_event_info_screen.dart';
import 'package:biso/presentation/screens/big_events/big_event_programme_screen.dart';
import 'package:biso/presentation/screens/big_events/big_event_updates_screen.dart';
import 'package:biso/providers/big_events/big_event_screen_providers.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/biso_screen_harness.dart';
import '../../../helpers/test_value.dart';
import 'big_event_test_kit.dart';

Future<void> pumpPage(
  WidgetTester tester,
  Widget screen,
  BigEventViewState state, {
  Locale? locale,
  double textScale = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  // A fresh ProviderScope for each pump in a test.
  await tester.pumpWidget(const SizedBox());
  final user = testValueProvider<String?>('u1');
  await pumpBisoScreen(
    tester,
    screen,
    overrides: [
      bigEventViewProvider(tripSlug).overrideWith(() => FakeTripView(state)),
      bigEventsUserIdProvider.overrideWith((ref) => ref.watch(user)),
      bigEventSessionPendingProvider.overrideWithValue(false),
      bigEventsClockProvider.overrideWithValue(() => tripNow),
      bigEventLinkOpenerProvider.overrideWithValue(OpenedLinks().call),
    ],
    size: tallPhone,
    locale: locale,
    textScale: textScale,
  );
  await tester.pump();
}

void main() {
  testWidgets('programme groups by Oslo day', (tester) async {
    final view = tripView(
      phase: BigEventPhase.during,
      programme: [
        // 23:30 in Oslo on the 24th, though already 22:30 UTC.
        programmeItem(
          'a',
          'Welcome party',
          DateTime.utc(2027, 1, 24, 22, 30),
          endsAt: DateTime.utc(2027, 1, 25, 1),
          place: 'Main hall',
        ),
        programmeItem('b', 'Slalom', DateTime.utc(2027, 1, 25, 9)),
        programmeItem('c', 'Dinner', DateTime.utc(2027, 1, 24, 17)),
      ],
      moment: BigEventMoment(
        now: programmeItem('b', 'Slalom', DateTime.utc(2027, 1, 25, 9)),
      ),
    );
    await pumpPage(
      tester,
      const BigEventProgrammeScreen(slug: tripSlug),
      showing(view),
    );
    expect(find.text('Sunday 24 January'), findsOneWidget);
    expect(find.text('Monday 25 January'), findsOneWidget);
    expect(topOf(tester, 'Dinner'), lessThan(topOf(tester, 'Welcome party')));
    expect(
      topOf(tester, 'Welcome party'),
      lessThan(topOf(tester, 'Monday 25 January')),
    );
    expect(
      topOf(tester, 'Monday 25 January'),
      lessThan(topOf(tester, 'Slalom')),
    );
    // Ends after midnight: both days.
    expect(find.textContaining('Jan 25 02:00'), findsOneWidget);
    expect(find.text('Main hall'), findsOneWidget);
    expect(find.text('Now'), findsOneWidget);
  });

  testWidgets('programme headers read Norwegian', (tester) async {
    final view = tripView(
      programme: [programmeItem('a', 'Middag', DateTime.utc(2027, 1, 24, 17))],
    );
    await pumpPage(
      tester,
      const BigEventProgrammeScreen(slug: tripSlug),
      showing(view),
      locale: const Locale('no'),
    );
    expect(find.text('søndag 24. januar'), findsOneWidget);
  });

  testWidgets('an empty programme says it is coming', (tester) async {
    await pumpPage(
      tester,
      const BigEventProgrammeScreen(slug: tripSlug),
      showing(tripView()),
    );
    expect(find.text('The programme is coming soon'), findsOneWidget);
  });

  testWidgets('updates put pinned important first', (tester) async {
    final view = tripView(
      phase: BigEventPhase.during,
      updates: [
        tripUpdate(
          '1',
          'Newest note',
          DateTime.utc(2027, 1, 25, 12),
          body: 'a\nb',
        ),
        tripUpdate(
          '2',
          'Road closed',
          DateTime.utc(2027, 1, 24, 15),
          important: true,
          pinned: true,
        ),
        tripUpdate('3', 'Older note', DateTime.utc(2027, 1, 24, 18)),
      ],
    );
    await pumpPage(
      tester,
      const BigEventUpdatesScreen(slug: tripSlug),
      showing(view),
    );
    expect(
      topOf(tester, 'Road closed'),
      lessThan(topOf(tester, 'Newest note')),
    );
    expect(topOf(tester, 'Newest note'), lessThan(topOf(tester, 'Older note')));
    expect(find.text('IMPORTANT'), findsOneWidget);
    expect(find.text('a\nb'), findsOneWidget);
  });

  testWidgets('an automatic update carries its label', (tester) async {
    final view = tripView(
      updates: [
        BigEventUpdate(
          id: 'x',
          title: 'Bus delayed',
          body: '',
          sentAt: DateTime.utc(2027, 1, 24, 12),
          important: false,
          pinned: false,
          automatic: true,
        ),
      ],
    );
    await pumpPage(
      tester,
      const BigEventUpdatesScreen(slug: tripSlug),
      showing(view),
    );
    expect(find.text('AUTOMATIC'), findsOneWidget);
  });

  testWidgets('info page renders its html', (tester) async {
    final view = tripView(
      info: const [
        BigEventInfoPage(
          id: 'p1',
          title: 'Getting there',
          html: '<p>Take the <strong>bus</strong> at noon.</p>',
        ),
      ],
    );
    await pumpPage(
      tester,
      const BigEventInfoScreen(slug: tripSlug, infoId: 'p1'),
      showing(view),
    );
    expect(find.text('Getting there'), findsOneWidget);
    expect(find.textContaining('Take the', findRichText: true), findsOneWidget);
  });

  testWidgets('a saved view says when it was last updated', (tester) async {
    final slalom = programmeItem('s', 'Slalom', DateTime.utc(2027, 1, 19, 13));
    final view = tripView(
      phase: BigEventPhase.during,
      programme: [slalom],
      moment: BigEventMoment(now: slalom, today: [slalom]),
      updates: [tripUpdate('u', 'Road closed', DateTime.utc(2027, 1, 19))],
    );
    BigEventViewState saved(DateTime cachedAt) => BigEventViewState(
      view: view,
      cachedAt: cachedAt,
      error: BigEventsApiErrorKind.network,
    );

    await pumpPage(
      tester,
      const BigEventUpdatesScreen(slug: tripSlug),
      saved(DateTime.utc(2027, 1, 20, 7, 5)),
    );
    expect(find.text('Road closed'), findsOneWidget);
    // 07:05 UTC is 08:05 in Oslo.
    expect(find.text('Last updated 08:05'), findsOneWidget);

    // Saved yesterday: what was on then isn't on now.
    await pumpPage(
      tester,
      const BigEventProgrammeScreen(slug: tripSlug),
      saved(DateTime.utc(2027, 1, 19, 20)),
    );
    expect(find.text('Slalom'), findsOneWidget);
    expect(find.text('Last updated Tue, Jan 19 21:00'), findsOneWidget);
    expect(find.text('Now'), findsNothing);

    await pumpPage(
      tester,
      const BigEventProgrammeScreen(slug: tripSlug),
      showing(view),
    );
    expect(find.textContaining('Last updated'), findsNothing);
    expect(find.text('Now'), findsOneWidget);
  });

  testWidgets('an unknown info id shows the not-found state', (tester) async {
    await pumpPage(
      tester,
      const BigEventInfoScreen(slug: tripSlug, infoId: 'nope'),
      showing(tripView()),
    );
    expect(find.text('Page not found'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);
  });
}
