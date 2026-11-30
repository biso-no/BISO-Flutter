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

BigEventSummary _summary(String slug, {DateTime? endsAt}) => BigEventSummary(
  slug: slug,
  name: 'Trip $slug',
  phase: BigEventPhase.before,
  startsAt: DateTime.utc(2027, 1, 24, 10),
  endsAt: endsAt ?? DateTime.utc(2027, 1, 27, 15),
  daysToGo: 4,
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

  test('keeps the last list per account, and only for that account', () async {
    final events = [_summary('wg-2027'), _summary('buddy')];
    await cache.writeList('u1', events);

    expect(await cache.readList('u1'), events);
    expect(await cache.readList('u2'), isNull);
    // u2 used the cache, so u1's list is gone.
    expect(await _keys(), isEmpty);

    await cache.writeList('u2', events);
    await cache.writeList('u2', const []);
    expect(await cache.readList('u2'), isNull);
    expect(await _keys(), isEmpty);
  });

  test('a trip that ended more than 7 days ago goes, with its ticks', () async {
    var now = DateTime.utc(2027, 2, 3, 15);
    cache = BigEventCache(now: () => now);
    final over = _view('WG'); // Ends 27 January 15:00.
    final later = _summary('spring', endsAt: DateTime.utc(2027, 4, 1));
    await cache.write('u1', 'wg-2027', 'no', over, savedAt: savedAt);
    await cache.write('u1', 'wg-2027', 'en', over, savedAt: savedAt);
    await cache.writeList('u1', [_summary('wg-2027'), later]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(BigEventCache.checklistKey('u1', 'wg-2027'), [
      'c1',
    ]);
    await prefs.setStringList(BigEventCache.checklistKey('u1', 'spring'), [
      'c2',
    ]);

    // Exactly 7 days after the end: still kept.
    expect((await cache.read('u1', 'wg-2027', 'no'))?.view, over);
    expect(await cache.readList('u1'), [_summary('wg-2027'), later]);

    now = now.add(const Duration(minutes: 1));
    expect(await cache.readList('u1'), [later]);
    expect(await _keys(), {
      'big_event_list_u1',
      'big_event_checklist_u1_spring',
    });

    // Nor is a trip that is over saved again.
    await cache.write('u1', 'wg-2027', 'no', over, savedAt: savedAt);
    await cache.writeList('u1', [_summary('wg-2027')]);
    expect(await _keys(), {'big_event_checklist_u1_spring'});
  });

  test('clearAccount forgets the account and nobody else', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'big_event_checklist_u1_wg-2027': <String>['c1'],
      'big_event_checklist_u2_wg-2027': <String>['c1'],
      'language': 'no',
    });
    await cache.write('u1', 'wg-2027', 'no', _view('WG'), savedAt: savedAt);
    await cache.write('u1', 'wg-2027', 'en', _view('WG'), savedAt: savedAt);
    await cache.writeList('u1', [_summary('wg-2027')]);

    await cache.clearAccount('u1');

    expect(await _keys(), {'big_event_checklist_u2_wg-2027', 'language'});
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
