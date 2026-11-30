import 'dart:async';

import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/presentation/widgets/biso/biso.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'big_event_test_kit.dart';

void main() {
  testWidgets('not on the list offers connect your ticket', (tester) async {
    final opened = OpenedLinks();
    await pumpTrip(
      tester,
      failed(BigEventsApiErrorKind.notParticipant),
      opened: opened,
    );
    expect(find.text('No ticket is connected to this account'), findsOneWidget);
    await tester.tap(find.text('Connect your ticket'));
    await tester.pump();
    expect(opened.uris, [Uri.parse('https://biso.no/connect/help')]);
  });

  testWidgets('no overflow at large text', (tester) async {
    const long =
        'Vinterlekene for studenter fra hele landet med et ekstra langt navn';
    const longPlace = 'Storefjell Resort Hotell, Golsfjellet, Buskerud';
    final longBus = BigEventBus(
      name: 'Buss 12 · Oslo sentralstasjon → Storefjell Resort Hotell',
      departsAt: DateTime.utc(2027, 1, 24, 13),
      meetingPoint: 'BI Nydalen, hovedinngangen ved sykkelparkeringen',
      mapsUrl: 'https://maps.example.com/nydalen',
      arrivalNote: 'Fremme på hotellet rundt klokken atten om kvelden',
      contactName: 'Kari-Anne Nordmann-Østby',
      contactPhone: '+47 900 00 000',
    );
    const room = BigEventRoom(
      name: 'Room',
      number: '214B',
      roommates: [
        'Ola Nordmann-Hansen',
        'Ingrid Kristiansen-Berg',
        'Sander Østby',
      ],
    );
    const contacts = [
      BigEventContact(
        id: 'k1',
        name: 'Kari-Anne Nordmann-Østby',
        role: 'Turleder og ansvarlig for sikkerhet',
        phone: '+47 900 00 000',
        email: 'kari-anne.nordmann-ostby@studentorganisasjonen.biso.no',
        emergency: true,
      ),
    ];
    const links = [
      BigEventLink(
        id: 'l',
        label: 'Gi oss tilbakemelding om hvordan turen var for deg',
        url: 'https://forms.example.com/wg',
      ),
    ];
    final today = [
      programmeItem(
        't1',
        'Slalåmkonkurranse i bakken ved heis tre for alle påmeldte lag',
        DateTime.utc(2027, 1, 25, 13),
        endsAt: DateTime.utc(2027, 1, 25, 15),
        place: 'Bakken ved heis tre, rett ved siden av resepsjonen',
      ),
      programmeItem(
        't2',
        'Middag i hovedrestauranten med tema og premieutdeling',
        DateTime.utc(2027, 1, 25, 17, 30),
        place: 'Hovedrestauranten',
      ),
    ];
    final updates = [
      tripUpdate(
        'u',
        'Afterski er flyttet innendørs på grunn av sterk vind i fjellet',
        DateTime.utc(2027, 1, 25, 13),
        body: 'Samme tid, men i hallen ved resepsjonen. Ta med godt humør!',
        important: true,
        pinned: true,
      ),
    ];
    BigEventView view(BigEventPhase phase, {int? day, int? daysToGo}) =>
        tripView(
          phase: phase,
          day: day,
          daysToGo: daysToGo,
          name: long,
          placeName: longPlace,
          buses: BigEventBuses(out: longBus, home: longBus, published: true),
          room: room,
          groups: const [
            BigEventGroup(
              kind: BigEventGroupKind.buddy,
              name: 'Faddergruppe Fjellgeitene fra Bergen',
              members: ['Ola Nordmann-Hansen', 'Ingrid Kristiansen-Berg'],
            ),
          ],
          programme: today,
          moment: BigEventMoment(
            now: today.first,
            next: today.last,
            today: today,
          ),
          checklist: const [
            BigEventChecklistItem(
              id: 'ticket',
              text: 'Billetten er koblet til appen din og klar til bruk',
              auto: BigEventChecklistAuto.ticket,
              done: true,
            ),
            BigEventChecklistItem(
              id: 'pack',
              text: 'Pakk skiklær, legitimasjon, lader og godt humør',
            ),
          ],
          info: const [
            BigEventInfoPage(id: 'i1', title: 'Pakkeliste', html: '<p>x</p>'),
            BigEventInfoPage(id: 'i2', title: 'Regler', html: '<p>y</p>'),
          ],
          contacts: contacts,
          links: links,
          updates: updates,
        );

    final states = <String, BigEventViewState>{
      'before': showing(view(BigEventPhase.before, daysToGo: 10)),
      'during': showing(view(BigEventPhase.during, day: 2)),
      'going home': showing(view(BigEventPhase.goingHome, day: 4)),
      'after': showing(view(BigEventPhase.after)),
      'stale': BigEventViewState(
        view: view(BigEventPhase.during, day: 2),
        cachedAt: DateTime.utc(2027, 1, 19, 18),
        error: BigEventsApiErrorKind.network,
      ),
      'not on the list': failed(BigEventsApiErrorKind.notParticipant),
      'over': failed(BigEventsApiErrorKind.notFound),
      'error': failed(BigEventsApiErrorKind.server),
    };
    for (final MapEntry(:key, :value) in states.entries) {
      await pumpTrip(tester, value, textScale: 2, locale: const Locale('no'));
      expect(tester.takeException(), isNull, reason: key);
    }
    await pumpTrip(
      tester,
      failed(BigEventsApiErrorKind.unauthorized),
      userId: null,
      textScale: 2,
      locale: const Locale('no'),
    );
    expect(tester.takeException(), isNull, reason: 'signed out');
  });

  testWidgets('a saved view offline says when it was last updated', (
    tester,
  ) async {
    final trip = await pumpTrip(
      tester,
      BigEventViewState(
        view: tripView(daysToGo: 4),
        cachedAt: DateTime.utc(2027, 1, 20, 7, 5),
        error: BigEventsApiErrorKind.network,
      ),
    );
    // 07:05 UTC is 08:05 in Oslo.
    expect(find.text('Last updated 08:05'), findsOneWidget);
    expect(find.text('10 days to go', findRichText: true), findsNothing);
    expect(find.text('4 days to go', findRichText: true), findsOneWidget);

    trip.view.afterRefresh = showing(tripView(daysToGo: 4));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(trip.view.refreshes, 1);
    expect(find.textContaining('Last updated'), findsNothing);
  });

  testWidgets('a saved view shows at once while the trip is fetched', (
    tester,
  ) async {
    await pumpTrip(
      tester,
      BigEventViewState(
        view: tripView(daysToGo: 4),
        cachedAt: DateTime.utc(2027, 1, 19, 17),
        refreshing: true,
      ),
    );
    expect(find.text('4 days to go', findRichText: true), findsOneWidget);
    // Saved on another day: the day is named.
    expect(
      find.text('Last updated Tue, Jan 19 18:00 · Updating…'),
      findsOneWidget,
    );
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a view saved on an earlier day leaves out now, next and today', (
    tester,
  ) async {
    final slalom = programmeItem('s', 'Slalom', DateTime.utc(2027, 1, 19, 13));
    BigEventViewState savedAt(DateTime cachedAt) => BigEventViewState(
      view: tripView(
        phase: BigEventPhase.during,
        day: 2,
        room: const BigEventRoom(name: 'R', number: '214'),
        moment: BigEventMoment(now: slalom, today: [slalom]),
      ),
      cachedAt: cachedAt,
      error: BigEventsApiErrorKind.network,
    );

    // Saved last night: its "now" and its "today" are yesterday's.
    await pumpTrip(tester, savedAt(DateTime.utc(2027, 1, 19, 20)));
    expect(find.text('Last updated Tue, Jan 19 21:00'), findsOneWidget);
    expect(find.text('NOW'), findsNothing);
    expect(find.text('TODAY'), findsNothing);
    expect(find.text('YOUR ROOM'), findsOneWidget);

    // Saved this morning: still today's.
    await pumpTrip(tester, savedAt(DateTime.utc(2027, 1, 20, 6)));
    expect(find.text('NOW'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
  });

  testWidgets('every state pulls to refresh', (tester) async {
    final states = [
      showing(tripView(daysToGo: 3)),
      failed(BigEventsApiErrorKind.notParticipant),
      failed(BigEventsApiErrorKind.notFound),
      failed(BigEventsApiErrorKind.server),
    ];
    for (final state in states) {
      final trip = await pumpTrip(tester, state, size: const Size(390, 844));
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(trip.view.refreshes, 1, reason: '$state');
    }
  });

  testWidgets('signed out asks to sign in', (tester) async {
    await pumpTrip(
      tester,
      failed(BigEventsApiErrorKind.unauthorized),
      userId: null,
    );
    expect(find.text('Sign in to see your trip'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign In'), findsOneWidget);
  });

  testWidgets('a session still being restored waits instead of sign in', (
    tester,
  ) async {
    // A push tap that cold-starts the app lands here before auth is known.
    await pumpTrip(
      tester,
      failed(BigEventsApiErrorKind.unauthorized),
      userId: null,
      sessionPending: true,
    );
    expect(find.text('Sign in to see your trip'), findsNothing);
    expect(find.byType(BisoSkeleton), findsWidgets);
  });

  testWidgets('a 401 with a saved view keeps showing the trip', (tester) async {
    await pumpTrip(
      tester,
      BigEventViewState(
        view: tripView(daysToGo: 4),
        cachedAt: DateTime.utc(2027, 1, 20, 7, 5),
        error: BigEventsApiErrorKind.unauthorized,
      ),
    );
    expect(find.text('Sign in to see your trip'), findsNothing);
    expect(find.text('4 days to go', findRichText: true), findsOneWidget);
    expect(find.text('Last updated 08:05'), findsOneWidget);
  });

  testWidgets("another account never sees the previous account's trip", (
    tester,
  ) async {
    final trip = await pumpTrip(
      tester,
      showing(tripView(daysToGo: 4, name: "Ada's trip")),
    );
    expect(find.text("Ada's trip"), findsWidgets);

    trip.view.hold = Completer();
    trip.signIn('u2');
    await tester.pump();
    await tester.pump();
    expect(find.text("Ada's trip"), findsNothing);
    expect(find.byType(BisoSkeleton), findsWidgets);
  });

  testWidgets('an over trip says so, in neutral words without travel', (
    tester,
  ) async {
    await pumpTrip(tester, failed(BigEventsApiErrorKind.notFound));
    expect(find.text('This trip is over'), findsOneWidget);
    expect(find.text('Your trip'), findsOneWidget);

    // Seen as an event without travel, then gone.
    final trip = await pumpTrip(
      tester,
      showing(tripView(daysToGo: 1, travel: false, name: 'Buddy week')),
    );
    trip.view.afterRefresh = failed(BigEventsApiErrorKind.notFound);
    await trip.view.refresh();
    await tester.pumpAndSettle();
    expect(find.text('This event is over'), findsOneWidget);
    // Nor is the page titled a trip (R25).
    expect(find.text('Your trip'), findsNothing);
    expect(find.text('Buddy week'), findsOneWidget);
  });

  testWidgets('a failure without a saved view offers a retry', (tester) async {
    final trip = await pumpTrip(tester, failed(BigEventsApiErrorKind.network));
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(trip.view.refreshes, 1);
  });
}
