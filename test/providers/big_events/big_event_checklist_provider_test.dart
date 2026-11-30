import 'package:biso/providers/big_events/big_event_checklist_provider.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The checklist of [slug] for [userId], read from the device.
Future<(ProviderContainer, BigEventChecklistNotifier)> _open(
  String slug, {
  String? userId = 'u1',
}) async {
  final container = ProviderContainer(
    retry: noAutomaticRetry,
    overrides: [bigEventsUserIdProvider.overrideWithValue(userId)],
  );
  addTearDown(container.dispose);
  container.listen(bigEventChecklistProvider(slug), (_, _) {});
  final notifier = container.read(bigEventChecklistProvider(slug).notifier);
  await notifier.loaded;
  return (container, notifier);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('ticks survive a restart', () async {
    final (first, ticks) = await _open('wg-2027');
    expect(first.read(bigEventChecklistProvider('wg-2027')), isEmpty);

    await ticks.toggle('c1');
    await ticks.toggle('c2');
    await ticks.toggle('c2');
    expect(first.read(bigEventChecklistProvider('wg-2027')), {'c1'});
    first.dispose();

    final (next, _) = await _open('wg-2027');
    expect(next.read(bigEventChecklistProvider('wg-2027')), {'c1'});

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('big_event_checklist_u1_wg-2027'), ['c1']);
  });

  test('each event has its own ticks', () async {
    final (_, wg) = await _open('wg-2027');
    await wg.toggle('c1');

    final (fadder, _) = await _open('fadder');
    expect(fadder.read(bigEventChecklistProvider('fadder')), isEmpty);
  });

  test('signed out, ticks are kept in memory only', () async {
    final (container, ticks) = await _open('wg-2027', userId: null);
    await ticks.toggle('c1');

    expect(container.read(bigEventChecklistProvider('wg-2027')), {'c1'});
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  test('a corrupt stored value starts empty instead of throwing', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'big_event_checklist_u1_wg-2027': 'not a list',
    });
    final (container, ticks) = await _open('wg-2027');
    expect(container.read(bigEventChecklistProvider('wg-2027')), isEmpty);

    await ticks.toggle('c1');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('big_event_checklist_u1_wg-2027'), ['c1']);
  });
}
