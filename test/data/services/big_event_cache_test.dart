import 'dart:convert';

import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_event_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BigEventView _view(String name) => BigEventView(
  event: BigEventInfo(
    slug: 'wg-2027',
    name: name,
    startsAt: DateTime.utc(2027, 1, 24, 10),
    endsAt: DateTime.utc(2027, 1, 27, 15),
    travel: true,
  ),
  phase: const BigEventPhaseInfo(
    phase: BigEventPhase.before,
    days: 4,
    daysToGo: 3,
  ),
  me: const BigEventMe(firstName: 'Ada', connected: true),
  room: const BigEventRoom(name: 'Cabin', number: '12', roommates: ['Bo']),
  checklist: const [BigEventChecklistItem(id: 'c1', text: 'Pack')],
);

Future<Set<String>> _keys() async =>
    (await SharedPreferences.getInstance()).getKeys();

void main() {
  final savedAt = DateTime.utc(2027, 1, 20, 8, 30);
  late BigEventCache cache;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    cache = BigEventCache();
  });

  test('keeps the last view per account, event and language', () async {
    await cache.write('u1', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);

    final entry = await cache.read('u1', 'wg-2027', 'no');
    expect(entry?.view, _view('WG'));
    expect(entry?.savedAt, savedAt);
    expect(await cache.read('u1', 'wg-2027', 'en'), isNull);
    expect(await cache.read('u1', 'other', 'no'), isNull);

    final prefs = await SharedPreferences.getInstance();
    final stored = jsonDecode(
      prefs.getString('big_event_view_u1_wg-2027_no')!,
    ) as Map<String, dynamic>;
    expect(stored['savedAt'], '2027-01-20T08:30:00.000Z');
    expect(stored['view'], _view('WG').toJson());
  });

  test('clear removes the event in both languages and nothing else', () async {
    await cache.write('u1', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);
    await cache.write('u1', 'wg-2027', 'en', _view('WG'), savedAt: savedAt);
    await cache.write('u1', 'other', 'no', _view('Other'), savedAt: savedAt);

    await cache.clear('u1', 'wg-2027');

    expect(await _keys(), {'big_event_view_u1_other_no'});
  });

  test(
    "another account's views are never read, and go when it is used",
    () async {
      await cache.write('u1', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);

      expect(await cache.read('u2', 'wg-2027', 'no'), isNull);
      expect(await _keys(), isEmpty);

      await cache.write('u1', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);
      await cache.write('u2', 'wg-2027', 'no', _view('Mine'), savedAt: savedAt);
      expect(await _keys(), {'big_event_view_u2_wg-2027_no'});
    },
  );

  test('a corrupt entry reads as nothing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'big_event_view_u1_wg-2027_no': 'not json',
      'big_event_view_u1_wg-2027_en': jsonEncode({'savedAt': 'x', 'view': 1}),
    });

    expect(await cache.read('u1', 'wg-2027', 'no'), isNull);
    expect(await cache.read('u1', 'wg-2027', 'en'), isNull);
  });

  test('leaves keys that are not big event views alone', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'big_event_checklist_u1_wg-2027': <String>['c1'],
      'language': 'no',
    });

    await cache.write('u2', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);

    expect(await _keys(), {
      'big_event_checklist_u1_wg-2027',
      'language',
      'big_event_view_u2_wg-2027_no',
    });
  });
}
