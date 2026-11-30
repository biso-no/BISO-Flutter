import 'package:equatable/equatable.dart';

import 'big_event_parts.dart';

export 'big_event_parts.dart'
    show
        BigEventBus,
        BigEventBuses,
        BigEventChecklistAuto,
        BigEventChecklistItem,
        BigEventContact,
        BigEventGroup,
        BigEventGroupKind,
        BigEventInfoPage,
        BigEventLink,
        BigEventMoment,
        BigEventProgrammeItem,
        BigEventRoom,
        BigEventUpdate;

enum BigEventPhase {
  before('before'),
  during('during'),
  goingHome('going_home'),
  after('after'),
  hidden('hidden');

  const BigEventPhase(this.wire);

  final String wire;

  /// An unknown value is [hidden]: show nothing rather than guess.
  static BigEventPhase parse(Object? value) {
    for (final phase in values) {
      if (phase.wire == value) return phase;
    }
    return hidden;
  }
}

/// One row of `GET /api/big-events`.
class BigEventSummary extends Equatable {
  const BigEventSummary({
    required this.slug,
    required this.name,
    required this.phase,
    required this.startsAt,
    required this.endsAt,
    this.daysToGo,
  });

  factory BigEventSummary.fromJson(Map<String, dynamic> json) =>
      BigEventSummary(
        slug: string(json['slug']),
        name: string(json['name']),
        phase: BigEventPhase.parse(json['phase']),
        startsAt: time(json['startsAt']),
        endsAt: time(json['endsAt']),
        daysToGo: json['daysToGo'] is num
            ? (json['daysToGo'] as num).toInt()
            : null,
      );

  final String slug;
  final String name;
  final BigEventPhase phase;
  final DateTime startsAt;
  final DateTime endsAt;
  final int? daysToGo;

  /// The wire shape, so `fromJson(toJson())` is an equal summary. The Home
  /// card's offline list stores this.
  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    'phase': phase.wire,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'endsAt': endsAt.toUtc().toIso8601String(),
    'daysToGo': daysToGo,
  };

  @override
  List<Object?> get props => [slug, name, phase, startsAt, endsAt, daysToGo];
}

class BigEventInfo extends Equatable {
  const BigEventInfo({
    required this.slug,
    required this.name,
    required this.startsAt,
    required this.endsAt,
    this.placeName,
    this.placeAddress,
    this.heroImageUrl,
    this.travel = false,
  });

  factory BigEventInfo.fromJson(Map<String, dynamic> json) => BigEventInfo(
    slug: string(json['slug']),
    name: string(json['name']),
    startsAt: time(json['startsAt']),
    endsAt: time(json['endsAt']),
    placeName: optString(json['placeName']),
    placeAddress: optString(json['placeAddress']),
    heroImageUrl: optString(json['heroImageUrl']),
    travel: flag(json['travel']),
  );

  final String slug;
  final String name;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? placeName;
  final String? placeAddress;
  final String? heroImageUrl;

  /// Whether the event has travel. Without it the screens use neutral
  /// words, "event" rather than "trip".
  final bool travel;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'endsAt': endsAt.toUtc().toIso8601String(),
    'placeName': placeName,
    'placeAddress': placeAddress,
    'heroImageUrl': heroImageUrl,
    'travel': travel,
  };

  @override
  List<Object?> get props => [
    slug,
    name,
    startsAt,
    endsAt,
    placeName,
    placeAddress,
    heroImageUrl,
    travel,
  ];
}

class BigEventPhaseInfo extends Equatable {
  const BigEventPhaseInfo({
    required this.phase,
    this.day,
    this.days = 0,
    this.daysToGo,
  });

  factory BigEventPhaseInfo.fromJson(Map<String, dynamic> json) =>
      BigEventPhaseInfo(
        phase: BigEventPhase.parse(json['phase']),
        day: _int(json['day']),
        days: _int(json['days']) ?? 0,
        daysToGo: _int(json['daysToGo']),
      );

  final BigEventPhase phase;
  final int? day;
  final int days;
  final int? daysToGo;

  Map<String, dynamic> toJson() => {
    'phase': phase.wire,
    'day': day,
    'days': days,
    'daysToGo': daysToGo,
  };

  @override
  List<Object?> get props => [phase, day, days, daysToGo];
}

int? _int(Object? value) => value is num ? value.toInt() : null;

class BigEventMe extends Equatable {
  const BigEventMe({
    required this.firstName,
    this.connected = false,
    this.membershipValid,
  });

  factory BigEventMe.fromJson(Map<String, dynamic> json) => BigEventMe(
    firstName: string(json['firstName']),
    connected: flag(json['connected']),
    membershipValid: json['membershipValid'] is bool
        ? json['membershipValid'] as bool
        : null,
  );

  final String firstName;
  final bool connected;
  final bool? membershipValid;

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'connected': connected,
    'membershipValid': membershipValid,
  };

  @override
  List<Object?> get props => [firstName, connected, membershipValid];
}

/// `GET /api/big-events/{slug}`: everything the trip screen renders.
class BigEventView extends Equatable {
  const BigEventView({
    required this.event,
    required this.phase,
    required this.me,
    this.buses = const BigEventBuses(),
    this.room,
    this.groups = const [],
    this.programme = const [],
    this.moment = const BigEventMoment(),
    this.checklist = const [],
    this.info = const [],
    this.contacts = const [],
    this.links = const [],
    this.updates = const [],
  });

  factory BigEventView.fromJson(Map<String, dynamic> json) => BigEventView(
    event: BigEventInfo.fromJson(asMap(json['event'])),
    phase: BigEventPhaseInfo.fromJson(asMap(json['phase'])),
    me: BigEventMe.fromJson(asMap(json['me'])),
    buses: BigEventBuses.fromJson(asMap(json['buses'])),
    room: json['room'] is Map
        ? BigEventRoom.fromJson(asMap(json['room']))
        : null,
    groups: mapList(json['groups']).map(BigEventGroup.fromJson).toList(),
    programme: mapList(json['programme'])
        .map(BigEventProgrammeItem.fromJson)
        .toList(),
    moment: BigEventMoment.fromJson(asMap(json['moment'])),
    checklist: mapList(json['checklist'])
        .map(BigEventChecklistItem.fromJson)
        .toList(),
    info: mapList(json['info']).map(BigEventInfoPage.fromJson).toList(),
    contacts: mapList(json['contacts']).map(BigEventContact.fromJson).toList(),
    links: mapList(json['links']).map(BigEventLink.fromJson).toList(),
    updates: mapList(json['updates']).map(BigEventUpdate.fromJson).toList(),
  );

  final BigEventInfo event;
  final BigEventPhaseInfo phase;
  final BigEventMe me;
  final BigEventBuses buses;
  final BigEventRoom? room;
  final List<BigEventGroup> groups;
  final List<BigEventProgrammeItem> programme;
  final BigEventMoment moment;
  final List<BigEventChecklistItem> checklist;
  final List<BigEventInfoPage> info;
  final List<BigEventContact> contacts;
  final List<BigEventLink> links;
  final List<BigEventUpdate> updates;

  /// The wire shape, so `fromJson(toJson())` is an equal view. The offline
  /// cache stores this.
  Map<String, dynamic> toJson() => {
    'event': event.toJson(),
    'phase': phase.toJson(),
    'me': me.toJson(),
    'buses': buses.toJson(),
    'room': room?.toJson(),
    'groups': [for (final g in groups) g.toJson()],
    'programme': [for (final p in programme) p.toJson()],
    'moment': moment.toJson(),
    'checklist': [for (final c in checklist) c.toJson()],
    'info': [for (final i in info) i.toJson()],
    'contacts': [for (final c in contacts) c.toJson()],
    'links': [for (final l in links) l.toJson()],
    'updates': [for (final u in updates) u.toJson()],
  };

  @override
  List<Object?> get props => [
    event,
    phase,
    me,
    buses,
    room,
    groups,
    programme,
    moment,
    checklist,
    info,
    contacts,
    links,
    updates,
  ];
}
