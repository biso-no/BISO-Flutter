import 'dart:async';

import 'package:biso/data/models/bus_checkin.dart';
import 'package:biso/data/services/bus_checkin_api_client.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';

Never _unset(String name) =>
    throw StateError('FakeBusCheckinApi.$name was not set');

/// A [BusCheckinApi] whose answers each test sets.
class FakeBusCheckinApi implements BusCheckinApi {
  FutureOr<List<BusCheckinEvent>> Function() onFetchAccess = () =>
      _unset('onFetchAccess');
  FutureOr<BusList> Function(String slug, String busId, String leg)
  onFetchBusList = (_, _, _) => _unset('onFetchBusList');
  FutureOr<ScanAnswer> Function(String code) onScan = (_) => _unset('onScan');
  FutureOr<TickAnswer> Function(String participantId, bool undo) onTick = (
    _,
    _,
  ) => _unset('onTick');

  int accessCalls = 0;

  /// The language each call asked in, in order.
  final locales = <String>[];
  final busListCalls = <(String slug, String busId, String leg)>[];
  final scans = <(String slug, String busId, String leg, String code)>[];
  final ticks =
      <(String slug, String busId, String leg, String participantId, bool)>[];

  @override
  Future<List<BusCheckinEvent>> fetchAccess({required String locale}) async {
    accessCalls++;
    locales.add(locale);
    return onFetchAccess();
  }

  @override
  Future<BusList> fetchBusList(
    String slug,
    String busId,
    String leg, {
    required String locale,
  }) async {
    busListCalls.add((slug, busId, leg));
    locales.add(locale);
    return onFetchBusList(slug, busId, leg);
  }

  @override
  Future<ScanAnswer> scan(
    String slug, {
    required String busId,
    required String leg,
    required String code,
    required String locale,
  }) async {
    scans.add((slug, busId, leg, code));
    locales.add(locale);
    return onScan(code);
  }

  @override
  Future<TickAnswer> tick(
    String slug, {
    required String busId,
    required String leg,
    required String participantId,
    required String locale,
    bool undo = false,
  }) async {
    ticks.add((slug, busId, leg, participantId, undo));
    locales.add(locale);
    return onTick(participantId, undo);
  }
}

/// A check-in access answer that never touches the network. A null value
/// stays loading forever.
class FixedBusCheckinAccess extends BusCheckinAccessNotifier {
  FixedBusCheckinAccess(this.value);

  final BusCheckinAccessState? value;
  int freshCalls = 0;
  final forcedCalls = <bool>[];

  @override
  Future<BusCheckinAccessState> build() {
    final value = this.value;
    return value == null
        ? Completer<BusCheckinAccessState>().future
        : Future.value(value);
  }

  @override
  Future<void> ensureFresh({bool force = false}) async {
    freshCalls++;
    forcedCalls.add(force);
  }
}

/// Bus 2 leaves for Storefjell on Sunday 24 January 2027 at 14:00 Oslo time
/// and comes home on Wednesday 27 January at 12:00.
final testBus2 = BusCheckinBus(
  id: 'bus-2',
  name: 'Buss 2',
  campusId: '1',
  outDepartsAt: DateTime.utc(2027, 1, 24, 13),
  homeDepartsAt: DateTime.utc(2027, 1, 27, 11),
);

final testBus4 = BusCheckinBus(
  id: 'bus-4',
  name: 'Buss 4',
  campusId: '1',
  outDepartsAt: DateTime.utc(2027, 1, 24, 14),
  homeDepartsAt: DateTime.utc(2027, 1, 27, 12),
);

final testWinterGames = BusCheckinEvent(
  slug: 'wg-2027',
  name: 'Winter Games 2027',
  legs: const ['out', 'home'],
  buses: [testBus2, testBus4],
);

final testSummerCamp = BusCheckinEvent(
  slug: 'summer-2027',
  name: 'Summer Camp 2027',
  legs: const ['out', 'home'],
  buses: [
    BusCheckinBus(
      id: 'bus-s1',
      name: 'Sommerbuss',
      outDepartsAt: DateTime.utc(2027, 6, 10, 8),
      homeDepartsAt: DateTime.utc(2027, 6, 12, 14),
    ),
  ],
);

/// Access to Winter Games only.
final grantedWinterGames = BusCheckinGranted([testWinterGames]);

/// 10:00 Oslo time on the day the buses leave.
final testOutDay = DateTime.utc(2027, 1, 24, 9);

/// 09:00 Oslo time on the day the buses come home.
final testHomeDay = DateTime.utc(2027, 1, 27, 8);
