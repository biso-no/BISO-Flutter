import 'package:biso/data/models/big_event_view.dart';
import 'package:biso/data/services/big_events_api_client.dart';
import 'package:biso/presentation/screens/big_events/big_event_screen.dart';

import 'dart:async';
import 'dart:io';

import 'package:biso/providers/big_events/big_event_screen_providers.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/biso_screen_harness.dart';
import '../../../helpers/test_value.dart';

/// Fixtures and fakes for the big event screens.

const tripSlug = 'winter-games-2027';

/// Thursday 20 January 2027, 08:30 in Oslo.
final tripNow = DateTime.utc(2027, 1, 20, 7, 30);

/// Tall enough that every card on the trip screen is laid out.
const tallPhone = Size(390, 5000);

BigEventProgrammeItem programmeItem(
  String id,
  String title,
  DateTime startsAt, {
  DateTime? endsAt,
  String? place,
}) => BigEventProgrammeItem(
  id: id,
  title: title,
  startsAt: startsAt,
  endsAt: endsAt,
  place: place,
);

BigEventUpdate tripUpdate(
  String id,
  String title,
  DateTime sentAt, {
  String body = '',
  bool important = false,
  bool pinned = false,
}) => BigEventUpdate(
  id: id,
  title: title,
  body: body,
  sentAt: sentAt,
  important: important,
  pinned: pinned,
);

final outBus = BigEventBus(
  name: 'Bus 2 · Oslo → Storefjell',
  departsAt: DateTime.utc(2027, 1, 24, 13),
  meetingPoint: 'BI Nydalen, main entrance',
  mapsUrl: 'https://maps.example.com/nydalen',
  contactName: 'Kari N.',
  contactPhone: '+47 900 00 000',
);

final homeBus = BigEventBus(
  name: 'Bus 2 · Storefjell → Oslo',
  departsAt: DateTime.utc(2027, 1, 27, 11),
  meetingPoint: "The hotel's main entrance",
  arrivalNote: 'Arrives at BI Nydalen around 15:30',
);

BigEventView tripView({
  BigEventPhase phase = BigEventPhase.before,
  int? day,
  int days = 4,
  int? daysToGo,
  String name = 'Winter Games 2027',
  String? placeName = 'Storefjell',
  bool travel = true,
  BigEventBuses buses = const BigEventBuses(),
  BigEventRoom? room,
  List<BigEventGroup> groups = const [],
  List<BigEventProgrammeItem> programme = const [],
  BigEventMoment moment = const BigEventMoment(),
  List<BigEventChecklistItem> checklist = const [],
  List<BigEventInfoPage> info = const [],
  List<BigEventContact> contacts = const [],
  List<BigEventLink> links = const [],
  List<BigEventUpdate> updates = const [],
}) => BigEventView(
  event: BigEventInfo(
    slug: tripSlug,
    name: name,
    placeName: placeName,
    startsAt: DateTime.utc(2027, 1, 24, 13),
    endsAt: DateTime.utc(2027, 1, 27, 15),
    travel: travel,
  ),
  phase: BigEventPhaseInfo(
    phase: phase,
    day: day,
    days: days,
    daysToGo: daysToGo,
  ),
  me: const BigEventMe(firstName: 'Ada', connected: true),
  buses: buses,
  room: room,
  groups: groups,
  programme: programme,
  moment: moment,
  checklist: checklist,
  info: info,
  contacts: contacts,
  links: links,
  updates: updates,
);

/// The trip view notifier, answering [state] and counting refreshes. Like
/// the real one it rebuilds when the student changes.
class FakeTripView extends AsyncNotifier<BigEventViewState>
    implements BigEventViewNotifier {
  FakeTripView(this._state);

  BigEventViewState _state;

  /// What the next refresh answers; the same state when null.
  BigEventViewState? afterRefresh;

  /// While set, a build waits for it: a fetch still running.
  Completer<BigEventViewState>? hold;
  int refreshes = 0;

  @override
  String get slug => tripSlug;

  @override
  Future<BigEventViewState> build() async {
    ref.watch(bigEventsUserIdProvider);
    final hold = this.hold;
    if (hold != null) return hold.future;
    return _state;
  }

  @override
  Future<void> refresh() async {
    refreshes++;
    _state = afterRefresh ?? _state;
    state = AsyncData(_state);
  }
}

/// Records what the screen opens outside the app.
class OpenedLinks {
  final List<Uri> uris = [];

  Future<bool> call(Uri uri) async {
    uris.add(uri);
    return true;
  }
}

/// The pumped trip screen: its view notifier, and who is signed in.
class TripHarness {
  TripHarness(this.view, this._signIn);

  final FakeTripView view;
  final void Function(String? userId) _signIn;

  void signIn(String? userId) => _signIn(userId);
}

/// Pumps the trip screen showing [state], for the signed-in student [userId]
/// (null: signed out, or still being restored when [sessionPending]).
Future<TripHarness> pumpTrip(
  WidgetTester tester,
  BigEventViewState state, {
  String? userId = 'u1',
  bool sessionPending = false,
  OpenedLinks? opened,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale? locale,
  Size size = tallPhone,
  bool routed = false,
  List<RouteBase> extraRoutes = const [],
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  // A fresh ProviderScope for each pump in a test.
  await tester.pumpWidget(const SizedBox());
  final fake = FakeTripView(state);
  final user = testValueProvider<String?>(userId);
  await pumpBisoScreen(
    tester,
    const BigEventScreen(slug: tripSlug),
    overrides: [
      bigEventViewProvider(tripSlug).overrideWith(() => fake),
      bigEventsUserIdProvider.overrideWith((ref) => ref.watch(user)),
      bigEventSessionPendingProvider.overrideWithValue(sessionPending),
      bigEventsClockProvider.overrideWithValue(() => tripNow),
      bigEventLinkOpenerProvider.overrideWithValue(
        (opened ?? OpenedLinks()).call,
      ),
    ],
    textScale: textScale,
    brightness: brightness,
    locale: locale,
    size: size,
    routed: routed,
    extraRoutes: extraRoutes,
  );
  await tester.pump();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(BigEventScreen)),
  );
  return TripHarness(
    fake,
    (userId) => container.read(user.notifier).state = userId,
  );
}

BigEventViewState showing(BigEventView view) => BigEventViewState(view: view);

BigEventViewState failed(BigEventsApiErrorKind kind) =>
    BigEventViewState(error: kind);

/// The top edge of [text] on screen.
double topOf(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text, findRichText: true).first).dy;

/// Loads Roboto from the Flutter SDK, so text measures as it does on a
/// phone. The test font draws every glyph a full em wide, which no real
/// font does. Once loaded it stays for the rest of the test file.
Future<void> loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  expect(root, isNotNull, reason: 'flutter test sets FLUTTER_ROOT');
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    final file = File('$fonts/Roboto-$weight.ttf');
    expect(file.existsSync(), isTrue, reason: file.path);
    loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
  }
  await loader.load();
}
