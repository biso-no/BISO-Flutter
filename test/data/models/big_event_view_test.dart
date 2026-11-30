import 'package:biso/data/models/big_event_view.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> item(String id, String startsAt) => {
  'id': id,
  'title': 'Item $id',
  'startsAt': startsAt,
  'endsAt': null,
  'note': null,
  'place': 'Hall',
};

Map<String, dynamic> fullView() => {
  'event': {
    'slug': 'wg-2027',
    'name': 'WG 2027',
    'placeName': 'Trysil',
    'placeAddress': 'Fjellveien 1',
    'startsAt': '2027-01-24T10:00:00.000Z',
    'endsAt': '2027-01-27T15:00:00.000Z',
    'heroImageUrl': 'https://example.com/h.jpg',
    'travel': true,
  },
  'phase': {'phase': 'going_home', 'day': 4, 'days': 4, 'daysToGo': null},
  'me': {'firstName': 'Ada', 'connected': true, 'membershipValid': true},
  'buses': {
    'out': {
      'name': 'Bus 1',
      'arrivalNote': 'Be early',
      'contactName': 'Per',
      'contactPhone': '+4711111111',
      'departsAt': '2027-01-24T05:30:00.000Z',
      'mapsUrl': 'https://maps.example.com',
      'meetingPoint': 'BI Oslo',
    },
    'home': null,
    'published': true,
  },
  'room': {
    'name': 'Cabin',
    'number': '12',
    'roommates': ['Bo', 'Cy'],
  },
  'groups': [
    {
      'kind': 'buddy',
      'name': 'Buddies',
      'members': ['Bo'],
    },
    {'kind': 'team', 'name': 'Red', 'members': <String>[]},
  ],
  'programme': [item('a', '2027-01-24T12:00:00.000Z')],
  'moment': {
    'now': item('a', '2027-01-24T12:00:00.000Z'),
    'next': item('b', '2027-01-24T14:00:00.000Z'),
    'today': [item('a', '2027-01-24T12:00:00.000Z')],
  },
  'checklist': [
    {'id': 'c1', 'text': 'Ticket', 'auto': 'ticket', 'done': true},
    {'id': 'c2', 'text': 'Pack', 'auto': null, 'done': null},
  ],
  'info': [
    {'id': 'i1', 'title': 'Food', 'html': '<p>Yum</p>'},
  ],
  'contacts': [
    {
      'id': 'k1',
      'name': 'Kari',
      'role': 'Leader',
      'phone': '+47222',
      'email': 'k@example.com',
      'emergency': true,
    },
  ],
  'links': [
    {'id': 'l1', 'label': 'Map', 'url': 'https://example.com/map'},
  ],
  'updates': [
    {
      'id': 'u1',
      'title': 'Hi',
      'body': 'Welcome',
      'important': true,
      'pinned': false,
      'sentAt': '2027-01-20T08:00:00.000Z',
      'automatic': false,
    },
  ],
};

void main() {
  test('parses a full view and survives missing optional fields', () {
    final view = BigEventView.fromJson(fullView());
    expect(view.event.slug, 'wg-2027');
    expect(view.event.travel, isTrue);
    expect(view.event.startsAt, DateTime.utc(2027, 1, 24, 10));
    expect(view.event.startsAt.isUtc, isTrue);
    expect(view.phase.phase, BigEventPhase.goingHome);
    expect(view.phase.day, 4);
    expect(view.me.membershipValid, isTrue);
    expect(view.buses.out?.name, 'Bus 1');
    expect(view.buses.out?.departsAt, DateTime.utc(2027, 1, 24, 5, 30));
    expect(view.buses.home, isNull);
    expect(view.buses.published, isTrue);
    expect(view.room?.number, '12');
    expect(view.room?.roommates, ['Bo', 'Cy']);
    expect(view.groups.first.kind, BigEventGroupKind.buddy);
    expect(view.moment.next?.id, 'b');
    expect(view.moment.today, hasLength(1));
    expect(view.checklist.first.auto, BigEventChecklistAuto.ticket);
    expect(view.contacts.single.emergency, isTrue);
    expect(view.updates.single.sentAt, DateTime.utc(2027, 1, 20, 8));

    final bare = BigEventView.fromJson({
      'event': {
        'slug': 's',
        'name': 'N',
        'startsAt': '2027-01-24T10:00:00Z',
        'endsAt': '2027-01-27T10:00:00Z',
      },
      'phase': {'phase': 'before', 'days': 4, 'daysToGo': 3},
      'me': {'firstName': 'Ada'},
    });
    expect(bare.event.placeName, isNull);
    expect(bare.event.travel, isFalse);
    expect(bare.room, isNull);
    expect(bare.buses.out, isNull);
    expect(bare.buses.published, isFalse);
    expect(bare.programme, isEmpty);
    expect(bare.moment.now, isNull);
    expect(bare.moment.today, isEmpty);
    expect(bare.updates, isEmpty);
    expect(bare.phase.daysToGo, 3);
    expect(bare.me.membershipValid, isNull);
  });

  test('unknown phase is hidden, unknown kinds fall back', () {
    final json = fullView()
      ..['phase'] = {'phase': 'someday', 'days': 4}
      ..['groups'] = [
        {'kind': 'mystery', 'name': 'X', 'members': <String>[]},
      ]
      ..['checklist'] = [
        {'id': 'c', 'text': 'T', 'auto': 'passport', 'done': null},
      ];
    final view = BigEventView.fromJson(json);
    expect(view.phase.phase, BigEventPhase.hidden);
    expect(view.groups.single.kind, BigEventGroupKind.other);
    expect(view.checklist.single.auto, isNull);

    final summary = BigEventSummary.fromJson({
      'slug': 's',
      'name': 'N',
      'phase': 'weird',
      'startsAt': '2027-01-24T10:00:00.000Z',
      'endsAt': '2027-01-27T10:00:00.000Z',
      'daysToGo': null,
    });
    expect(summary.phase, BigEventPhase.hidden);
    expect(summary.daysToGo, isNull);
  });

  test('a list field of the wrong type reads as empty', () {
    final json = fullView()
      ..['room'] = {'name': 'Cabin', 'number': '12', 'roommates': 'Bo, Cy'}
      ..['groups'] = [
        {
          'kind': 'buddy',
          'name': 'Buddies',
          'members': {'a': 'Bo'},
        },
      ];
    final view = BigEventView.fromJson(json);
    expect(view.room?.number, '12');
    expect(view.room?.roommates, isEmpty);
    expect(view.groups.single.name, 'Buddies');
    expect(view.groups.single.members, isEmpty);
  });

  test('toJson round-trips', () {
    final view = BigEventView.fromJson(fullView());
    expect(BigEventView.fromJson(view.toJson()), view);

    final bare = BigEventView.fromJson({
      'event': {
        'slug': 's',
        'name': 'N',
        'startsAt': '2027-01-24T10:00:00Z',
        'endsAt': '2027-01-27T10:00:00Z',
      },
      'phase': {'phase': 'after'},
      'me': {'firstName': 'Ada'},
    });
    expect(BigEventView.fromJson(bare.toJson()), bare);

    final summary = BigEventSummary(
      slug: 'wg-2027',
      name: 'WG 2027',
      phase: BigEventPhase.goingHome,
      startsAt: DateTime.utc(2027, 1, 24, 10),
      endsAt: DateTime.utc(2027, 1, 27, 15),
    );
    expect(BigEventSummary.fromJson(summary.toJson()), summary);
    final counting = BigEventSummary.fromJson({
      ...summary.toJson(),
      'phase': 'before',
      'daysToGo': 3,
    });
    expect(BigEventSummary.fromJson(counting.toJson()), counting);
  });
}
