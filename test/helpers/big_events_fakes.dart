import 'dart:async';

import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_value.dart';

const bigEventSlug = 'wg-2027';
const bigEventsNetworkFailure = BigEventsApiException(
  BigEventsApiErrorKind.network,
);

/// The big events API as the tests want it: [view] or [viewFailure] for
/// every view fetch, and with [hold] set, each fetch waits in [held] until
/// the test completes it.
class FakeBigEventsApi implements BigEventsApi {
  List<BigEventSummary> mine = const [];
  Object? mineFailure;

  /// The language of each list fetch.
  final List<String> mineLocales = [];

  BigEventView? view;
  Object? viewFailure;
  final List<String> viewLocales = [];

  /// The slug of each view fetch.
  final List<String> viewSlugs = [];

  bool hold = false;
  final List<Completer<void>> held = [];

  int get mineCalls => mineLocales.length;

  int get viewCalls => viewLocales.length;

  @override
  Future<List<BigEventSummary>> fetchMine({required String locale}) async {
    mineLocales.add(locale);
    if (mineFailure case final failure?) throw failure;
    return mine;
  }

  @override
  Future<BigEventView> fetchView(String slug, {required String locale}) async {
    viewLocales.add(locale);
    viewSlugs.add(slug);
    if (hold) {
      final gate = Completer<void>();
      held.add(gate);
      await gate.future;
    }
    if (viewFailure case final failure?) throw failure;
    return view!;
  }
}

class FakeLocale extends Notifier<Locale> implements LocaleNotifier {
  FakeLocale(this._initial);

  final String _initial;

  @override
  Locale build() => Locale(_initial);

  @override
  Future<void> setLocale(String languageCode) async =>
      state = Locale(languageCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

BigEventView bigEventView(String name) => BigEventView(
  event: BigEventInfo(
    slug: bigEventSlug,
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
  checklist: const [
    BigEventChecklistItem(id: 'c1', text: 'Pack'),
    BigEventChecklistItem(id: 'c2', text: 'Sleep'),
  ],
);

final bigEventsT0 = DateTime.utc(2027, 1, 20, 8, 30);

/// The app with [api], a signed-in student who can change, and a clock
/// that reads [now].
class BigEventsTestApp {
  BigEventsTestApp(
    FakeBigEventsApi api, {
    String? userId = 'u1',
    String locale = 'no',
  }) : _user = testValueProvider<String?>(userId) {
    container = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        bigEventsApiProvider.overrideWithValue(api),
        bigEventsClockProvider.overrideWithValue(() => now),
        bigEventsUserIdProvider.overrideWith((ref) => ref.watch(_user)),
        localeProvider.overrideWith(() => FakeLocale(locale)),
      ],
    );
    addTearDown(container.dispose);
  }

  final NotifierProvider<TestValue<String?>, String?> _user;
  late final ProviderContainer container;
  DateTime now = bigEventsT0;

  final _provider = bigEventViewProvider(bigEventSlug);

  void signIn(String? userId) => container.read(_user.notifier).state = userId;

  /// Starts watching the trip view, as the screen does.
  void watch() => container.listen(_provider, (_, _) {});

  /// Watches the trip view and returns it once no fetch runs behind it.
  Future<BigEventViewState> view() async {
    watch();
    var state = await container.read(_provider.future);
    for (var i = 0; state.refreshing && i < 10; i++) {
      await pumpEventQueue();
      state = await container.read(_provider.future);
    }
    return state;
  }

  Future<void> refresh() => container.read(_provider.notifier).refresh();

  AsyncValue<BigEventViewState> get async => container.read(_provider);

  BigEventViewState? get current => async.value;
}

/// The trip views saved on the device.
Future<Set<String>> bigEventViewKeys() async =>
    (await SharedPreferences.getInstance())
        .getKeys()
        .where((key) => key.startsWith('big_event_view_'))
        .toSet();
