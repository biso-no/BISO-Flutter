import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/presentation/screens/big_events/big_event_screen.dart';
import 'package:biso/providers/big_events/big_event_checklist_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'big_event_test_kit.dart';

final _breakfast = programmeItem(
  'p1',
  'Breakfast',
  DateTime.utc(2027, 1, 25, 7),
  place: 'Main restaurant',
);

Widget _page(String text) => Text(text, textDirection: TextDirection.ltr);

void main() {
  testWidgets("automatic checklist items can't be ticked", (tester) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 4,
          checklist: const [
            BigEventChecklistItem(
              id: 'ticket',
              text: 'Ticket connected to the app',
              auto: BigEventChecklistAuto.ticket,
              done: true,
            ),
            BigEventChecklistItem(
              id: 'membership',
              text: 'Membership valid',
              auto: BigEventChecklistAuto.membership,
              done: false,
            ),
            BigEventChecklistItem(id: 'pack', text: 'Pack ski clothes'),
          ],
        ),
      ),
      // A tick for an item the event no longer lists.
      prefs: {
        'big_event_checklist_u1_$tripSlug': ['gone'],
      },
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(BigEventScreen)),
    );
    Set<String> ticks() => container.read(bigEventChecklistProvider(tripSlug));
    final ticked = find.byIcon(CupertinoIcons.checkmark_square_fill);

    expect(find.text('Automatic'), findsNWidgets(2));
    expect(find.text('1 of 3'), findsOneWidget);
    expect(ticked, findsOneWidget);

    await tester.tap(find.text('Ticket connected to the app'));
    await tester.tap(find.text('Membership valid'));
    await tester.pumpAndSettle();
    expect(ticks(), {'gone'});
    expect(ticked, findsOneWidget);

    await tester.tap(find.text('Pack ski clothes'));
    await tester.pumpAndSettle();
    expect(ticks(), containsAll(['pack']));
    expect(ticked, findsNWidgets(2));
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('contacts call and email', (tester) async {
    final opened = OpenedLinks();
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 2,
          contacts: const [
            BigEventContact(
              id: 'k2',
              name: 'Ola',
              role: 'Bus lead',
              phone: '',
              email: ' ',
            ),
            BigEventContact(
              id: 'k1',
              name: 'Kari Nordmann',
              role: 'Trip lead',
              phone: '+47 900 00 000',
              email: 'kari@biso.no',
              emergency: true,
            ),
          ],
        ),
      ),
      opened: opened,
    );

    expect(find.text('Contacts'), findsOneWidget);
    // Blank numbers and addresses get no pill.
    expect(find.byIcon(CupertinoIcons.phone_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.envelope), findsOneWidget);
    expect(find.text('Emergency'), findsOneWidget);
    // Emergency contacts come first.
    expect(topOf(tester, 'Kari Nordmann'), lessThan(topOf(tester, 'Ola')));

    await tester.tap(find.text('+47 900 00 000'));
    await tester.pump();
    await tester.tap(find.text('kari@biso.no'));
    await tester.pump();
    expect(opened.uris, [
      Uri.parse('tel:+4790000000'),
      Uri.parse('mailto:kari@biso.no'),
    ]);
  });

  testWidgets('the bus card calls the bus contact and opens the map', (
    tester,
  ) async {
    final opened = OpenedLinks();
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 2,
          buses: BigEventBuses(out: outBus, published: true),
        ),
      ),
      opened: opened,
      routed: true,
      extraRoutes: [
        GoRoute(
          path: '/profile/member-pass',
          builder: (_, _) => _page('member pass page'),
        ),
      ],
    );
    expect(find.text('Bus contact: Kari N.'), findsOneWidget);
    await tester.tap(find.text('+47 900 00 000'));
    await tester.tap(find.text('Open in Maps'));
    await tester.pump();
    expect(opened.uris, [
      Uri.parse('tel:+4790000000'),
      Uri.parse('https://maps.example.com/nydalen'),
    ]);

    await tester.tap(find.text('Show my pass'));
    await tester.pumpAndSettle();
    expect(find.text('member pass page'), findsOneWidget);
  });

  testWidgets('tiles open the programme, practical info and updates', (
    tester,
  ) async {
    final routes = [
      GoRoute(
        path: '/big-events/:slug/programme',
        builder: (_, state) =>
            _page('programme of ${state.pathParameters['slug']}'),
      ),
      GoRoute(
        path: '/big-events/:slug/updates',
        builder: (_, _) => _page('updates page'),
      ),
      GoRoute(
        path: '/big-events/:slug/info/:infoId',
        builder: (_, state) => _page('info ${state.pathParameters['infoId']}'),
      ),
    ];
    final view = tripView(
      daysToGo: 2,
      programme: [_breakfast],
      info: const [
        BigEventInfoPage(id: 'pack', title: 'Packing list', html: ''),
        BigEventInfoPage(id: 'rules', title: 'Rules', html: ''),
      ],
      updates: [tripUpdate('u', 'Hello', DateTime.utc(2027, 1, 19))],
    );
    Future<void> open(String tile) async {
      await pumpTrip(tester, showing(view), routed: true, extraRoutes: routes);
      await tester.tap(find.text(tile));
      await tester.pumpAndSettle();
    }

    await open('Programme');
    expect(find.text('programme of $tripSlug'), findsOneWidget);

    await open('Updates');
    expect(find.text('updates page'), findsOneWidget);

    // More than one page: pick one from a list.
    await open('Practical info');
    await tester.tap(find.text('Rules'));
    await tester.pumpAndSettle();
    expect(find.text('info rules'), findsOneWidget);
  });

  testWidgets('the going-home day has the tiles, after the updates', (
    tester,
  ) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.goingHome,
          day: 4,
          buses: BigEventBuses(home: homeBus, published: true),
          programme: [_breakfast],
          info: const [BigEventInfoPage(id: 'i', title: 'Packing', html: '')],
          updates: [tripUpdate('u', 'Hello', DateTime.utc(2027, 1, 27, 8))],
          contacts: const [BigEventContact(id: 'k', name: 'Kari')],
          links: const [
            BigEventLink(id: 'f', label: 'Feedback', url: 'https://f.example'),
          ],
        ),
      ),
    );
    expect(find.text('Programme'), findsOneWidget);
    expect(find.text('Practical info'), findsOneWidget);
    expect(topOf(tester, 'YOUR BUS HOME'), lessThan(topOf(tester, 'UPDATES')));
    expect(topOf(tester, 'UPDATES'), lessThan(topOf(tester, 'Programme')));
    expect(topOf(tester, 'Programme'), lessThan(topOf(tester, 'Contacts')));
    expect(topOf(tester, 'Contacts'), lessThan(topOf(tester, 'Links')));
  });

  testWidgets('links may be an email address or a phone number', (
    tester,
  ) async {
    final opened = OpenedLinks();
    await pumpTrip(
      tester,
      showing(
        tripView(
          phase: BigEventPhase.after,
          links: const [
            BigEventLink(id: 'w', label: 'Feedback', url: 'https://f.example'),
            BigEventLink(
              id: 'm',
              label: 'Write to us',
              url: 'mailto:post@biso.no',
            ),
            BigEventLink(
              id: 't',
              label: 'Call the office',
              url: 'tel:+4790000000',
            ),
            BigEventLink(id: 'x', label: 'Sneaky', url: 'javascript:alert(1)'),
            BigEventLink(id: 'r', label: 'Relative', url: '/somewhere'),
          ],
        ),
      ),
      opened: opened,
    );
    expect(find.text('post@biso.no'), findsOneWidget);
    expect(find.text('+4790000000'), findsOneWidget);
    expect(find.text('Sneaky'), findsNothing);
    expect(find.text('Relative'), findsNothing);

    await tester.tap(find.text('Write to us'));
    await tester.tap(find.text('Call the office'));
    await tester.pump();
    expect(opened.uris, [
      Uri.parse('mailto:post@biso.no'),
      Uri.parse('tel:+4790000000'),
    ]);
  });

  testWidgets('tile labels break only between words', (tester) async {
    // Measured as on a phone, not with the test font's square glyphs.
    await tester.runAsync(loadRoboto);
    final view = tripView(
      daysToGo: 2,
      programme: [_breakfast],
      info: const [BigEventInfoPage(id: 'i', title: 'Pakkeliste', html: '')],
      updates: [tripUpdate('u', 'Hei', DateTime.utc(2027, 1, 19))],
    );
    for (final scale in [1.0, 1.3]) {
      await pumpTrip(
        tester,
        showing(view),
        textScale: scale,
        locale: const Locale('no'),
      );
      for (final label in ['Program', 'Praktisk info', 'Oppdateringer']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        for (final word in label.split(' ')) {
          final painter = TextPainter(
            text: TextSpan(text: word, style: paragraph.text.style),
            textScaler: paragraph.textScaler,
            textDirection: TextDirection.ltr,
          )..layout();
          expect(
            painter.width,
            lessThanOrEqualTo(paragraph.constraints.maxWidth),
            reason: '"$word" at text scale $scale',
          );
          painter.dispose();
        }
      }
      if (scale == 1.0) {
        // Two columns at normal size, as in the mockup.
        expect(
          tester.getTopLeft(find.text('Praktisk info')).dy,
          tester.getTopLeft(find.text('Program')).dy,
        );
      }
    }
  });

  testWidgets('tiles sit in two columns, as in the mockup', (tester) async {
    await pumpTrip(
      tester,
      showing(
        tripView(
          daysToGo: 2,
          programme: [_breakfast],
          info: const [BigEventInfoPage(id: 'i', title: 'Packing', html: '')],
          updates: [tripUpdate('u', 'Hello', DateTime.utc(2027, 1, 19))],
        ),
      ),
      // Wide enough for the test font's square glyphs.
      size: const Size(800, 5000),
    );
    final programme = tester.getTopLeft(find.text('Programme'));
    final info = tester.getTopLeft(find.text('Practical info'));
    final updates = tester.getTopLeft(find.text('Updates'));
    expect(info.dy, programme.dy);
    expect(info.dx, greaterThan(programme.dx));
    expect(updates.dy, greaterThan(programme.dy));
    expect(updates.dx, programme.dx);
  });
}
