import 'package:biso/data/models/big_event_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'big_event_test_kit.dart';

const _room = BigEventRoom(
  name: 'Room A',
  number: '214',
  roommates: ['Ola', 'Ingrid', 'Sander'],
);

final _breakfast = programmeItem(
  'p1',
  'Breakfast',
  DateTime.utc(2027, 1, 25, 7),
  place: 'Main restaurant',
);
final _slalom = programmeItem(
  'p2',
  'Slalom competition',
  DateTime.utc(2027, 1, 25, 13),
  endsAt: DateTime.utc(2027, 1, 25, 15),
  place: 'The slope by lift 3',
);
final _dinner = programmeItem(
  'p3',
  'Dinner',
  DateTime.utc(2027, 1, 25, 17, 30),
  place: 'Main restaurant',
);

void main() {
  testWidgets(
    'before shows the countdown, the out bus once published, room and checklist',
    (tester) async {
      const checklist = [
        BigEventChecklistItem(
          id: 'pack',
          text: 'Pack ski clothes, ID, charger',
        ),
      ];
      BigEventView before(BigEventBuses buses) => tripView(
        daysToGo: 10,
        buses: buses,
        room: _room,
        checklist: checklist,
      );

      // A bus the organizers haven't published yet stays hidden.
      await pumpTrip(
        tester,
        showing(before(BigEventBuses(out: outBus, published: false))),
      );
      expect(find.text('10 days to go', findRichText: true), findsOneWidget);
      expect(find.text('Winter Games 2027'), findsWidgets);
      expect(find.text('YOUR BUS OUT'), findsNothing);
      expect(find.text('YOUR ROOM'), findsOneWidget);
      expect(find.text('Room 214'), findsOneWidget);
      expect(find.text('With Ola, Ingrid and Sander'), findsOneWidget);
      expect(find.text('BEFORE YOU GO'), findsOneWidget);
      expect(find.text('Pack ski clothes, ID, charger'), findsOneWidget);

      await pumpTrip(
        tester,
        showing(before(BigEventBuses(out: outBus, published: true))),
      );
      expect(find.text('YOUR BUS OUT'), findsOneWidget);
      expect(find.text('Bus 2 · Oslo → Storefjell'), findsOneWidget);
      // 13:00 UTC is 14:00 in Oslo.
      expect(find.text('Leaves Sun, Jan 24 14:00'), findsOneWidget);
      expect(find.text('Meet at BI Nydalen, main entrance'), findsOneWidget);
      expect(find.text('Show my pass'), findsOneWidget);
      expect(
        topOf(tester, 'YOUR BUS OUT'),
        lessThan(topOf(tester, 'YOUR ROOM')),
      );
      expect(
        topOf(tester, 'YOUR ROOM'),
        lessThan(topOf(tester, 'BEFORE YOU GO')),
      );
    },
  );

  testWidgets('the latest update shows before the trip', (tester) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 3,
          updates: [
            tripUpdate('old', 'Bring a towel', DateTime.utc(2027, 1, 10)),
            tripUpdate(
              'new',
              'Ski rental orders close Friday',
              DateTime.utc(2027, 1, 19, 12),
            ),
          ],
        ),
      ),
    );
    expect(find.text('LATEST UPDATE'), findsOneWidget);
    expect(find.text('Ski rental orders close Friday'), findsOneWidget);
    expect(find.text('Bring a towel'), findsNothing);
  });

  testWidgets('before keeps pinned important updates on top of the latest', (
    tester,
  ) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 3,
          buses: BigEventBuses(out: outBus, published: true),
          updates: [
            tripUpdate(
              'early',
              'The buses leave 30 minutes early',
              DateTime.utc(2027, 1, 15),
              important: true,
              pinned: true,
            ),
            tripUpdate(
              'ski',
              'Ski rental orders close Friday',
              DateTime.utc(2027, 1, 19, 12),
            ),
          ],
        ),
      ),
    );
    expect(find.text('The buses leave 30 minutes early'), findsOneWidget);
    expect(find.text('Ski rental orders close Friday'), findsOneWidget);
    expect(topOf(tester, 'IMPORTANT'), lessThan(topOf(tester, 'YOUR BUS OUT')));
    expect(
      topOf(tester, 'YOUR BUS OUT'),
      lessThan(topOf(tester, 'LATEST UPDATE')),
    );
  });

  testWidgets('during shows important updates first and now and next', (
    tester,
  ) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.during,
          day: 2,
          days: 3,
          room: _room,
          moment: BigEventMoment(
            now: _slalom,
            next: _dinner,
            today: [_breakfast, _slalom, _dinner],
          ),
          updates: [
            tripUpdate(
              'u2',
              'Ski rental closes Friday',
              DateTime.utc(2027, 1, 25, 14),
            ),
            tripUpdate(
              'u1',
              'Afterski moved indoors',
              DateTime.utc(2027, 1, 25, 13),
              body: 'Same time, the hall by reception.',
              important: true,
              pinned: true,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Day 2 of 3'), findsOneWidget);
    expect(find.text('IMPORTANT'), findsOneWidget);
    expect(find.text('Afterski moved indoors'), findsOneWidget);
    expect(find.text('Same time, the hall by reception.'), findsOneWidget);
    // Only the important ones; the rest wait on the updates page.
    expect(find.text('Ski rental closes Friday'), findsNothing);

    expect(find.text('NOW'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('Slalom competition'), findsWidgets);
    expect(find.text('The slope by lift 3 · until 16:00'), findsOneWidget);
    expect(find.text('Dinner'), findsWidgets);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);

    expect(topOf(tester, 'IMPORTANT'), lessThan(topOf(tester, 'NOW')));
    expect(topOf(tester, 'NOW'), lessThan(topOf(tester, 'TODAY')));
    expect(topOf(tester, 'TODAY'), lessThan(topOf(tester, 'YOUR ROOM')));
  });

  testWidgets('the going-home day shows the home bus first', (tester) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.goingHome,
          day: 4,
          days: 4,
          room: _room,
          buses: BigEventBuses(out: outBus, home: homeBus, published: true),
          moment: BigEventMoment(
            today: [
              programmeItem(
                'c',
                'Check out, keys to reception',
                DateTime.utc(2027, 1, 27, 10),
              ),
            ],
          ),
          updates: [
            tripUpdate(
              'lost',
              'Lost something?',
              DateTime.utc(2027, 1, 27, 8),
              body: 'Lost & found is at reception until 11:45.',
            ),
            tripUpdate(
              'late',
              'The buses leave 30 minutes late',
              DateTime.utc(2027, 1, 26, 20),
              important: true,
              pinned: true,
            ),
          ],
          contacts: const [
            BigEventContact(id: 'k', name: 'Kari', phone: '+47 900 00 000'),
          ],
        ),
      ),
    );

    expect(find.text('Going home'), findsOneWidget);
    expect(find.text('YOUR BUS HOME'), findsOneWidget);
    expect(find.text('Bus 2 · Storefjell → Oslo'), findsOneWidget);
    expect(find.text('Arrives at BI Nydalen around 15:30'), findsOneWidget);
    expect(find.text('YOUR BUS OUT'), findsNothing);
    expect(find.text('YOUR ROOM'), findsNothing);
    // Pinned important updates come right after the bus (spec D6).
    expect(find.text('The buses leave 30 minutes late'), findsOneWidget);
    expect(
      topOf(tester, 'YOUR BUS HOME'),
      lessThan(topOf(tester, 'IMPORTANT')),
    );
    expect(topOf(tester, 'IMPORTANT'), lessThan(topOf(tester, 'TODAY')));
    expect(topOf(tester, 'TODAY'), lessThan(topOf(tester, 'UPDATES')));
    expect(topOf(tester, 'UPDATES'), lessThan(topOf(tester, 'Contacts')));
    // Nothing left out, so nothing to see.
    expect(find.text('See all updates'), findsNothing);
  });

  testWidgets('the going-home updates link to the rest when cut off', (
    tester,
  ) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.goingHome,
          day: 4,
          updates: [
            for (var i = 1; i <= 4; i++)
              tripUpdate('u$i', 'Update $i', DateTime.utc(2027, 1, 27, i)),
          ],
        ),
      ),
    );
    expect(find.text('Update 4'), findsOneWidget);
    expect(find.text('Update 2'), findsOneWidget);
    expect(find.text('Update 1'), findsNothing);
    expect(find.text('See all updates'), findsOneWidget);
  });

  testWidgets('after shows thanks and links', (tester) async {
    final opened = OpenedLinks();
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.after,
          room: _room,
          checklist: const [BigEventChecklistItem(id: 'a', text: 'Pack')],
          contacts: const [BigEventContact(id: 'k', name: 'Kari')],
          links: const [
            BigEventLink(
              id: 'f',
              label: 'Give feedback',
              url: 'https://forms.example.com/wg',
            ),
          ],
        ),
      ),
      opened: opened,
    );

    expect(find.text('Thanks for coming!'), findsOneWidget);
    expect(find.text('Links'), findsOneWidget);
    expect(find.text('YOUR ROOM'), findsNothing);
    expect(find.text('BEFORE YOU GO'), findsNothing);
    expect(find.text('Contacts'), findsNothing);

    await tester.tap(find.text('Give feedback'));
    await tester.pump();
    expect(opened.uris, [Uri.parse('https://forms.example.com/wg')]);
  });

  testWidgets("the room never shows the room's name", (tester) async {
    const named = BigEventRoom(
      name: "Kari Nordmann's room",
      number: '214',
      roommates: ['Ola'],
    );
    await pumpTrip(tester, showing(tripView(daysToGo: 5, room: named)));
    expect(find.text('YOUR ROOM'), findsOneWidget);
    expect(find.text('Room 214'), findsOneWidget);
    expect(find.textContaining('Kari Nordmann'), findsNothing);

    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.during,
          day: 1,
          days: 4,
          room: const BigEventRoom(name: "Kari Nordmann's room"),
        ),
      ),
    );
    expect(find.text('YOUR ROOM'), findsOneWidget);
    expect(find.text('Room number at check-in'), findsOneWidget);
    expect(find.textContaining('Kari Nordmann'), findsNothing);
  });

  testWidgets('Norwegian copy', (tester) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 10,
          room: const BigEventRoom(name: 'R', roommates: ['Ola', 'Ingrid']),
        ),
      ),
      locale: const Locale('no'),
    );
    expect(find.text('10 dager igjen', findRichText: true), findsOneWidget);
    expect(find.text('ROMMET DITT'), findsOneWidget);
    expect(find.text('Sammen med Ola og Ingrid'), findsOneWidget);
  });
}
