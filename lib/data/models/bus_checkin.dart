import 'package:equatable/equatable.dart';

import 'big_event_parts.dart'
    show asMap, flag, mapList, optString, optTime, string;

/// The way a check-in was made.
enum BusCheckinMethod {
  scan,
  manual;

  /// The api's token, or null for a missing or unknown one.
  static BusCheckinMethod? fromToken(Object? value) => switch (value) {
    'scan' => scan,
    'manual' => manual,
    _ => null,
  };
}

/// A bus the helper may work, with its departure for each leg.
class BusCheckinBus extends Equatable {
  const BusCheckinBus({
    required this.id,
    required this.name,
    this.campusId,
    this.outDepartsAt,
    this.homeDepartsAt,
  });

  factory BusCheckinBus.fromJson(Map<String, dynamic> json) => BusCheckinBus(
    id: string(json['id']),
    name: string(json['name']),
    campusId: optString(json['campusId']),
    outDepartsAt: optTime(json['outDepartsAt']),
    homeDepartsAt: optTime(json['homeDepartsAt']),
  );

  final String id;
  final String name;
  final String? campusId;
  final DateTime? outDepartsAt;
  final DateTime? homeDepartsAt;

  @override
  List<Object?> get props => [id, name, campusId, outDepartsAt, homeDepartsAt];
}

/// A big event the helper may check people in on.
class BusCheckinEvent extends Equatable {
  const BusCheckinEvent({
    required this.slug,
    required this.name,
    required this.legs,
    required this.buses,
  });

  factory BusCheckinEvent.fromJson(Map<String, dynamic> json) {
    final legs = json['legs'];
    return BusCheckinEvent(
      slug: string(json['slug']),
      name: string(json['name']),
      legs: legs is List
          ? [
              for (final leg in legs)
                if (leg is String) leg,
            ]
          : const [],
      buses: [
        for (final bus in mapList(json['buses'])) BusCheckinBus.fromJson(bus),
      ],
    );
  }

  final String slug;
  final String name;
  final List<String> legs;
  final List<BusCheckinBus> buses;

  @override
  List<Object?> get props => [slug, name, legs, buses];
}

/// One person on a bus's list.
class BusListPerson extends Equatable {
  const BusListPerson({
    required this.participantId,
    required this.name,
    required this.checkedIn,
    this.phone,
    this.at,
    this.method,
    this.rodeOut = false,
  });

  factory BusListPerson.fromJson(Map<String, dynamic> json) => BusListPerson(
    participantId: string(json['participantId']),
    name: string(json['name']),
    phone: optString(json['phone']),
    checkedIn: flag(json['checkedIn']),
    at: optTime(json['at']),
    method: BusCheckinMethod.fromToken(json['method']),
    rodeOut: flag(json['rodeOut']),
  );

  final String participantId;
  final String name;
  final String? phone;
  final bool checkedIn;
  final DateTime? at;
  final BusCheckinMethod? method;

  /// Home leg only: checked in on the way out.
  final bool rodeOut;

  /// This person ticked on (or off) by hand, with the time and method set
  /// to match.
  BusListPerson copyWithCheckin({
    required bool checkedIn,
    DateTime? at,
    BusCheckinMethod? method,
  }) => BusListPerson(
    participantId: participantId,
    name: name,
    phone: phone,
    checkedIn: checkedIn,
    at: at,
    method: method,
    rodeOut: rodeOut,
  );

  @override
  List<Object?> get props => [
    participantId,
    name,
    phone,
    checkedIn,
    at,
    method,
    rodeOut,
  ];
}

/// One bus's list on one leg: people not on board come first.
class BusList extends Equatable {
  const BusList({
    required this.busId,
    required this.busName,
    required this.leg,
    required this.onBoard,
    required this.total,
    required this.people,
    this.departsAt,
  });

  factory BusList.fromJson(Map<String, dynamic> json) {
    final bus = asMap(json['bus']);
    return BusList(
      busId: string(bus['id']),
      busName: string(bus['name']),
      leg: string(bus['leg']),
      departsAt: optTime(bus['departsAt']),
      onBoard: _count(json['onBoard']),
      total: _count(json['total']),
      people: [
        for (final person in mapList(json['people']))
          BusListPerson.fromJson(person),
      ],
    );
  }

  final String busId;
  final String busName;
  final String leg;
  final DateTime? departsAt;
  final int onBoard;
  final int total;
  final List<BusListPerson> people;

  @override
  List<Object?> get props => [
    busId,
    busName,
    leg,
    departsAt,
    onBoard,
    total,
    people,
  ];
}

/// What a scan at the door came to.
enum ScanResult {
  ok,
  already,
  wrongBus,
  notOnList,
  noBus,
  invalidPass,
  expiredPass;

  /// The api's token. A token this app does not know reads as an invalid
  /// pass, so the helper sees a red answer, not a crash.
  static ScanResult fromToken(Object? value) => switch (value) {
    'ok' => ok,
    'already' => already,
    'wrong_bus' => wrongBus,
    'not_on_list' => notOnList,
    'no_bus' => noBus,
    'expired_pass' => expiredPass,
    _ => invalidPass,
  };
}

class ScanAnswer extends Equatable {
  const ScanAnswer({
    required this.result,
    required this.onBoard,
    required this.total,
    this.name,
    this.busName,
    this.at,
  });

  factory ScanAnswer.fromJson(Map<String, dynamic> json) => ScanAnswer(
    result: ScanResult.fromToken(json['result']),
    name: optString(json['name']),
    busName: optString(json['busName']),
    at: optTime(json['at']),
    onBoard: _count(json['onBoard']),
    total: _count(json['total']),
  );

  final ScanResult result;
  final String? name;

  /// The bus they are seated on, when it is another one.
  final String? busName;
  final DateTime? at;
  final int onBoard;
  final int total;

  @override
  List<Object?> get props => [result, name, busName, at, onBoard, total];
}

/// The answer to a manual tick or undo.
class TickAnswer extends Equatable {
  const TickAnswer({
    required this.person,
    required this.onBoard,
    required this.total,
  });

  factory TickAnswer.fromJson(Map<String, dynamic> json) => TickAnswer(
    person: BusListPerson.fromJson(asMap(json['person'])),
    onBoard: _count(json['onBoard']),
    total: _count(json['total']),
  );

  final BusListPerson person;
  final int onBoard;
  final int total;

  @override
  List<Object?> get props => [person, onBoard, total];
}

int _count(Object? value) => value is num ? value.toInt() : 0;
