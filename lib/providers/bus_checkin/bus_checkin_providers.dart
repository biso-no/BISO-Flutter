import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/print_migration.dart';
import '../../core/utils/oslo_time.dart';
import '../../data/models/bus_checkin.dart';
import '../../data/services/bus_checkin_api_client.dart';
import '../auth/auth_provider.dart';
import '../ui/locale_provider.dart';

final busCheckinApiProvider = Provider<BusCheckinApi>(
  (ref) => BusCheckinApiClient(),
);

/// The clock access age and the day's leg are read from. Tests override it.
final busCheckinClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The language every check-in call asks in: `no`, or `en` for anything
/// else, as the big events trip asks. Read at each call, so a new language
/// shows from the next check, list read or scan.
final busCheckinLocaleProvider = Provider<String>(
  (ref) => ref.watch(
    localeProvider.select(
      (locale) => locale.languageCode == 'no' ? 'no' : 'en',
    ),
  ),
);

/// Who is checking people in: the signed-in user, or null. Separate so tests
/// can pin a user.
final busCheckinUserIdProvider = Provider<String?>(
  (ref) => ref.watch(authStateProvider.select((state) => state.signedInUserId)),
);

/// Which way the bus is going. [name] is the api's token.
enum BusCheckinLeg {
  out,
  home;

  static BusCheckinLeg? fromToken(Object? value) => switch (value) {
    'out' => out,
    'home' => home,
    _ => null,
  };
}

/// [event]'s leg for today: "home" on the Oslo day any of its buses leaves
/// for home, otherwise "out" (R4). The one default both the choose screen
/// and a remembered choice go by.
BusCheckinLeg defaultBusCheckinLeg(BusCheckinEvent event, DateTime now) {
  final today = osloToday(now);
  for (final bus in event.buses) {
    final home = bus.homeDepartsAt;
    if (home != null && osloCalendarDay(home) == today) {
      return BusCheckinLeg.home;
    }
  }
  return BusCheckinLeg.out;
}

// ---------------------------------------------------------------- access

/// Whether the signed-in user may check people in, and on which buses, as
/// the server says.
sealed class BusCheckinAccessState extends Equatable {
  const BusCheckinAccessState();

  @override
  List<Object?> get props => [];
}

class BusCheckinGranted extends BusCheckinAccessState {
  const BusCheckinGranted(this.events);

  final List<BusCheckinEvent> events;

  @override
  List<Object?> get props => [events];
}

/// No access (or the route is not deployed yet).
class BusCheckinDenied extends BusCheckinAccessState {
  const BusCheckinDenied();
}

class BusCheckinSignedOut extends BusCheckinAccessState {
  const BusCheckinSignedOut();
}

/// The server has no pass secret configured.
class BusCheckinNotConfigured extends BusCheckinAccessState {
  const BusCheckinNotConfigured();
}

/// The server could not be asked. Never cached.
class BusCheckinCheckFailed extends BusCheckinAccessState {
  const BusCheckinCheckFailed();
}

final busCheckinAccessProvider =
    AsyncNotifierProvider<BusCheckinAccessNotifier, BusCheckinAccessState>(
      BusCheckinAccessNotifier.new,
    );

/// The check-in access, kept in memory for [maxAge] and re-checked on resume,
/// as `ScannerAccessNotifier` keeps the scanner grant. Every scan and tick is
/// checked again on the server, so this only decides what to show.
class BusCheckinAccessNotifier extends AsyncNotifier<BusCheckinAccessState> {
  static const maxAge = Duration(minutes: 5);

  DateTime? _checkedAt;
  int _generation = 0;

  DateTime _now() => ref.read(busCheckinClockProvider)();

  @override
  Future<BusCheckinAccessState> build() async {
    final generation = ++_generation;
    _checkedAt = null;
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(ensureFresh()),
    );
    ref.onDispose(() {
      _generation++;
      lifecycle.dispose();
    });
    if (ref.watch(busCheckinUserIdProvider) == null) {
      return const BusCheckinSignedOut();
    }
    return _check(generation);
  }

  /// Asks the server again if the answer is older than [maxAge], failed, is
  /// "not ready", or [force] is set. The previous answer stays visible
  /// meanwhile, and only a definitive answer replaces a grant: when the
  /// server cannot be asked, check-in keeps working and the next call asks
  /// again.
  Future<void> ensureFresh({bool force = false}) async {
    if (ref.read(busCheckinUserIdProvider) == null) return;
    if (state.isLoading) return;
    final checkedAt = _checkedAt;
    final fresh = checkedAt != null && _now().difference(checkedAt) < maxAge;
    if (fresh && !force) return;

    final generation = _generation;
    final previous = state.value;
    state = const AsyncLoading<BusCheckinAccessState>();
    final next = await _check(generation);
    if (generation != _generation) return;
    state = AsyncData(
      next is BusCheckinCheckFailed && previous is BusCheckinGranted
          ? previous
          : next,
    );
  }

  Future<BusCheckinAccessState> _check(int generation) async {
    final startedAt = _now();
    final api = ref.read(busCheckinApiProvider);
    BusCheckinAccessState result;
    try {
      final events = await api.fetchAccess(
        locale: ref.read(busCheckinLocaleProvider),
      );
      result = events.isEmpty
          ? const BusCheckinDenied()
          : BusCheckinGranted(events);
    } on BusCheckinException catch (error) {
      result = switch (error.kind) {
        BusCheckinErrorKind.noAccess ||
        BusCheckinErrorKind.notFound => const BusCheckinDenied(),
        BusCheckinErrorKind.notConfigured => const BusCheckinNotConfigured(),
        // A 401 is a token hiccup (B5): never signed out over it.
        _ => const BusCheckinCheckFailed(),
      };
    } catch (_) {
      result = const BusCheckinCheckFailed();
    }
    if (generation == _generation) {
      // A check that could not be made leaves nothing fresh, and nor does
      // "not ready": check-in may be set up a minute later (R7).
      _checkedAt =
          result is BusCheckinCheckFailed || result is BusCheckinNotConfigured
          ? null
          : startedAt;
    }
    return result;
  }
}

// ---------------------------------------------------------------- choice

/// The bus and leg last chosen on this device, and the Oslo day it was
/// chosen on.
class BusCheckinChoice extends Equatable {
  const BusCheckinChoice({
    required this.slug,
    required this.busId,
    required this.leg,
    required this.day,
  });

  final String slug;
  final String busId;
  final BusCheckinLeg leg;

  /// An Oslo calendar day, at midnight UTC (see [osloCalendarDay]).
  final DateTime day;

  Map<String, String> toJson() => {
    'slug': slug,
    'busId': busId,
    'leg': leg.name,
    'day': day.toIso8601String().substring(0, 10),
  };

  /// A saved choice, or null for anything unreadable.
  static BusCheckinChoice? fromJson(Object? json) {
    if (json is! Map) return null;
    final slug = json['slug'];
    final busId = json['busId'];
    final leg = BusCheckinLeg.fromToken(json['leg']);
    final day = DateTime.tryParse('${json['day']}T00:00:00Z');
    if (slug is! String || slug.isEmpty) return null;
    if (busId is! String || busId.isEmpty) return null;
    if (leg == null || day == null) return null;
    return BusCheckinChoice(slug: slug, busId: busId, leg: leg, day: day);
  }

  @override
  List<Object?> get props => [slug, busId, leg, day];
}

/// A choice resolved against the access list: what the scanner works.
class BusCheckinSelection extends Equatable {
  const BusCheckinSelection({
    required this.event,
    required this.bus,
    required this.leg,
  });

  final BusCheckinEvent event;
  final BusCheckinBus bus;
  final BusCheckinLeg leg;

  String get slug => event.slug;

  @override
  List<Object?> get props => [event, bus, leg];
}

/// [choice] while its event and bus are still in [events]. A leg chosen on an
/// earlier Oslo day counts only while it is still the event's leg for today
/// ([defaultBusCheckinLeg], as the choose screen shows it), so a bus chosen
/// on the way out does not scan the way-out list on the home day.
BusCheckinSelection? resolveBusCheckinChoice(
  BusCheckinChoice? choice,
  List<BusCheckinEvent> events,
  DateTime now,
) {
  if (choice == null) return null;
  for (final event in events) {
    if (event.slug != choice.slug) continue;
    for (final bus in event.buses) {
      if (bus.id != choice.busId) continue;
      final today = osloToday(now);
      if (choice.day != today &&
          choice.leg != defaultBusCheckinLeg(event, now)) {
        return null;
      }
      return BusCheckinSelection(event: event, bus: bus, leg: choice.leg);
    }
  }
  return null;
}

String _choiceKey(String userId) => 'bus_checkin_choice_$userId';

final busCheckinChoiceProvider =
    AsyncNotifierProvider<BusCheckinChoiceNotifier, BusCheckinChoice?>(
      BusCheckinChoiceNotifier.new,
    );

/// Remembers the last bus and leg per account on this device, in
/// SharedPreferences under `bus_checkin_choice_<userId>` (B2, B6: nothing
/// else about check-in is kept on the device).
class BusCheckinChoiceNotifier extends AsyncNotifier<BusCheckinChoice?> {
  BusCheckinChoiceNotifier({Future<SharedPreferences> Function()? prefs})
    : _prefs = prefs ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _prefs;

  /// The account this build reads and writes for.
  String? _userId;

  @override
  Future<BusCheckinChoice?> build() async {
    final userId = _userId = ref.watch(busCheckinUserIdProvider);
    if (userId == null || userId.isEmpty) return null;
    try {
      final raw = (await _prefs()).getString(_choiceKey(userId));
      return raw == null ? null : BusCheckinChoice.fromJson(jsonDecode(raw));
    } catch (e) {
      logPrint('Bus check-in choice could not be read: $e');
      return null;
    }
  }

  /// Remembers [busId] of [slug] on [leg], chosen today.
  Future<void> choose({
    required String slug,
    required String busId,
    required BusCheckinLeg leg,
  }) async {
    final userId = _userId;
    if (userId == null || userId.isEmpty) return;
    final choice = BusCheckinChoice(
      slug: slug,
      busId: busId,
      leg: leg,
      day: osloToday(ref.read(busCheckinClockProvider)()),
    );
    state = AsyncData(choice);
    try {
      await (await _prefs()).setString(
        _choiceKey(userId),
        jsonEncode(choice.toJson()),
      );
    } catch (e) {
      logPrint('Bus check-in choice could not be saved: $e');
    }
  }

  /// Forgets the choice, so check-in opens on the bus list again.
  Future<void> clear() async {
    final userId = _userId;
    state = const AsyncData(null);
    if (userId == null || userId.isEmpty) return;
    try {
      await (await _prefs()).remove(_choiceKey(userId));
    } catch (e) {
      logPrint('Bus check-in choice could not be cleared: $e');
    }
  }
}

/// The remembered bus and leg, while they are still valid (see
/// [resolveBusCheckinChoice]); otherwise null.
final busCheckinSelectionProvider = Provider<BusCheckinSelection?>((ref) {
  final access = ref.watch(busCheckinAccessProvider).value;
  final choice = ref.watch(busCheckinChoiceProvider).value;
  if (access is! BusCheckinGranted) return null;
  return resolveBusCheckinChoice(
    choice,
    access.events,
    ref.watch(busCheckinClockProvider)(),
  );
});
