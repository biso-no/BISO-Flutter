import 'package:equatable/equatable.dart';

/// Tolerant JSON readers shared by the big event models. Missing or
/// wrongly typed fields become null, empty or a default, never an error.
Map<String, dynamic> asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> mapList(Object? value) => value is List
    ? [
        for (final item in value)
          if (item is Map) asMap(item),
      ]
    : const [];

/// The strings in [value] when it is a list; empty when it isn't one.
List<String> _stringList(Object? value) => value is List
    ? [
        for (final item in value)
          if (item is String) item,
      ]
    : const [];

String? optString(Object? value) => value is String ? value : null;

String string(Object? value) => value is String ? value : '';

bool flag(Object? value, {bool fallback = false}) =>
    value is bool ? value : fallback;

final DateTime _epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

/// An ISO string as UTC. Nothing is converted to local time.
DateTime? optTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toUtc() : null;

DateTime time(Object? value) => optTime(value) ?? _epoch;

String? isoOrNull(DateTime? value) => value?.toUtc().toIso8601String();

class BigEventBus extends Equatable {
  const BigEventBus({
    required this.name,
    this.arrivalNote,
    this.contactName,
    this.contactPhone,
    this.departsAt,
    this.mapsUrl,
    this.meetingPoint,
  });

  factory BigEventBus.fromJson(Map<String, dynamic> json) => BigEventBus(
    name: string(json['name']),
    arrivalNote: optString(json['arrivalNote']),
    contactName: optString(json['contactName']),
    contactPhone: optString(json['contactPhone']),
    departsAt: optTime(json['departsAt']),
    mapsUrl: optString(json['mapsUrl']),
    meetingPoint: optString(json['meetingPoint']),
  );

  final String name;
  final String? arrivalNote;
  final String? contactName;
  final String? contactPhone;
  final DateTime? departsAt;
  final String? mapsUrl;
  final String? meetingPoint;

  Map<String, dynamic> toJson() => {
    'name': name,
    'arrivalNote': arrivalNote,
    'contactName': contactName,
    'contactPhone': contactPhone,
    'departsAt': isoOrNull(departsAt),
    'mapsUrl': mapsUrl,
    'meetingPoint': meetingPoint,
  };

  @override
  List<Object?> get props => [
    name,
    arrivalNote,
    contactName,
    contactPhone,
    departsAt,
    mapsUrl,
    meetingPoint,
  ];
}

class BigEventBuses extends Equatable {
  const BigEventBuses({this.out, this.home, this.published = false});

  factory BigEventBuses.fromJson(Map<String, dynamic> json) => BigEventBuses(
    out: json['out'] is Map ? BigEventBus.fromJson(asMap(json['out'])) : null,
    home: json['home'] is Map
        ? BigEventBus.fromJson(asMap(json['home']))
        : null,
    published: flag(json['published']),
  );

  final BigEventBus? out;
  final BigEventBus? home;
  final bool published;

  Map<String, dynamic> toJson() => {
    'out': out?.toJson(),
    'home': home?.toJson(),
    'published': published,
  };

  @override
  List<Object?> get props => [out, home, published];
}

class BigEventRoom extends Equatable {
  const BigEventRoom({
    required this.name,
    this.number,
    this.roommates = const [],
  });

  factory BigEventRoom.fromJson(Map<String, dynamic> json) => BigEventRoom(
    name: string(json['name']),
    number: optString(json['number']),
    roommates: _stringList(json['roommates']),
  );

  final String name;
  final String? number;
  final List<String> roommates;

  Map<String, dynamic> toJson() => {
    'name': name,
    'number': number,
    'roommates': roommates,
  };

  @override
  List<Object?> get props => [name, number, roommates];
}

enum BigEventGroupKind {
  buddy,
  team,
  other;

  static BigEventGroupKind parse(Object? value) => switch (value) {
    'buddy' => buddy,
    'team' => team,
    _ => other,
  };
}

class BigEventGroup extends Equatable {
  const BigEventGroup({
    required this.kind,
    required this.name,
    this.members = const [],
  });

  factory BigEventGroup.fromJson(Map<String, dynamic> json) => BigEventGroup(
    kind: BigEventGroupKind.parse(json['kind']),
    name: string(json['name']),
    members: _stringList(json['members']),
  );

  final BigEventGroupKind kind;
  final String name;
  final List<String> members;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'name': name,
    'members': members,
  };

  @override
  List<Object?> get props => [kind, name, members];
}

class BigEventProgrammeItem extends Equatable {
  const BigEventProgrammeItem({
    required this.id,
    required this.title,
    required this.startsAt,
    this.endsAt,
    this.note,
    this.place,
  });

  factory BigEventProgrammeItem.fromJson(Map<String, dynamic> json) =>
      BigEventProgrammeItem(
        id: string(json['id']),
        title: string(json['title']),
        startsAt: time(json['startsAt']),
        endsAt: optTime(json['endsAt']),
        note: optString(json['note']),
        place: optString(json['place']),
      );

  final String id;
  final String title;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String? note;
  final String? place;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'endsAt': isoOrNull(endsAt),
    'note': note,
    'place': place,
  };

  @override
  List<Object?> get props => [id, title, startsAt, endsAt, note, place];
}

class BigEventMoment extends Equatable {
  const BigEventMoment({this.now, this.next, this.today = const []});

  factory BigEventMoment.fromJson(Map<String, dynamic> json) => BigEventMoment(
    now: json['now'] is Map
        ? BigEventProgrammeItem.fromJson(asMap(json['now']))
        : null,
    next: json['next'] is Map
        ? BigEventProgrammeItem.fromJson(asMap(json['next']))
        : null,
    today: mapList(json['today']).map(BigEventProgrammeItem.fromJson).toList(),
  );

  final BigEventProgrammeItem? now;
  final BigEventProgrammeItem? next;
  final List<BigEventProgrammeItem> today;

  Map<String, dynamic> toJson() => {
    'now': now?.toJson(),
    'next': next?.toJson(),
    'today': [for (final i in today) i.toJson()],
  };

  @override
  List<Object?> get props => [now, next, today];
}

enum BigEventChecklistAuto {
  ticket,
  membership;

  static BigEventChecklistAuto? parse(Object? value) => switch (value) {
    'ticket' => ticket,
    'membership' => membership,
    _ => null,
  };
}

class BigEventChecklistItem extends Equatable {
  const BigEventChecklistItem({
    required this.id,
    required this.text,
    this.auto,
    this.done,
  });

  factory BigEventChecklistItem.fromJson(Map<String, dynamic> json) =>
      BigEventChecklistItem(
        id: string(json['id']),
        text: string(json['text']),
        auto: BigEventChecklistAuto.parse(json['auto']),
        done: json['done'] is bool ? json['done'] as bool : null,
      );

  final String id;
  final String text;
  final BigEventChecklistAuto? auto;
  final bool? done;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'auto': auto?.name,
    'done': done,
  };

  @override
  List<Object?> get props => [id, text, auto, done];
}

class BigEventInfoPage extends Equatable {
  const BigEventInfoPage({
    required this.id,
    required this.title,
    required this.html,
  });

  factory BigEventInfoPage.fromJson(Map<String, dynamic> json) =>
      BigEventInfoPage(
        id: string(json['id']),
        title: string(json['title']),
        html: string(json['html']),
      );

  final String id;
  final String title;
  final String html;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'html': html};

  @override
  List<Object?> get props => [id, title, html];
}

class BigEventContact extends Equatable {
  const BigEventContact({
    required this.id,
    required this.name,
    this.role,
    this.phone,
    this.email,
    this.emergency = false,
  });

  factory BigEventContact.fromJson(Map<String, dynamic> json) =>
      BigEventContact(
        id: string(json['id']),
        name: string(json['name']),
        role: optString(json['role']),
        phone: optString(json['phone']),
        email: optString(json['email']),
        emergency: flag(json['emergency']),
      );

  final String id;
  final String name;
  final String? role;
  final String? phone;
  final String? email;
  final bool emergency;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'phone': phone,
    'email': email,
    'emergency': emergency,
  };

  @override
  List<Object?> get props => [id, name, role, phone, email, emergency];
}

class BigEventLink extends Equatable {
  const BigEventLink({
    required this.id,
    required this.label,
    required this.url,
  });

  factory BigEventLink.fromJson(Map<String, dynamic> json) => BigEventLink(
    id: string(json['id']),
    label: string(json['label']),
    url: string(json['url']),
  );

  final String id;
  final String label;
  final String url;

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'url': url};

  @override
  List<Object?> get props => [id, label, url];
}

class BigEventUpdate extends Equatable {
  const BigEventUpdate({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    this.important = false,
    this.pinned = false,
    this.automatic = false,
  });

  factory BigEventUpdate.fromJson(Map<String, dynamic> json) => BigEventUpdate(
    id: string(json['id']),
    title: string(json['title']),
    body: string(json['body']),
    sentAt: time(json['sentAt']),
    important: flag(json['important']),
    pinned: flag(json['pinned']),
    automatic: flag(json['automatic']),
  );

  final String id;
  final String title;
  final String body;
  final DateTime sentAt;
  final bool important;
  final bool pinned;
  final bool automatic;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'sentAt': sentAt.toUtc().toIso8601String(),
    'important': important,
    'pinned': pinned,
    'automatic': automatic,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    sentAt,
    important,
    pinned,
    automatic,
  ];
}
