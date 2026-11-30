import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/bus_checkin.dart';
import '../../data/services/bus_checkin_api_client.dart';
import 'bus_checkin_providers.dart';

/// Which list: a big event's bus on one leg (`out` or `home`).
typedef BusListQuery = ({String slug, String busId, String leg});

final busListProvider = AsyncNotifierProvider.autoDispose
    .family<BusListNotifier, BusList, BusListQuery>(BusListNotifier.new);

/// One bus's list. Ticking and undoing change the row at once (B4) and are
/// put back when the server refuses; the server's answer then sets the row
/// and the counts.
class BusListNotifier extends AsyncNotifier<BusList> {
  BusListNotifier(this.query);

  final BusListQuery query;

  /// Ticks and undos still waiting for the server. A refresh while any wait
  /// would show the row as it was, so it is held until they are done.
  int _pending = 0;

  /// A refresh was asked for, or may have landed on a pending tick, and is
  /// due once nothing is pending.
  bool _refreshDue = false;
  bool _refreshing = false;

  @override
  Future<BusList> build() => ref
      .read(busCheckinApiProvider)
      .fetchBusList(query.slug, query.busId, query.leg);

  /// Asks the server again, keeping the current list on screen meanwhile.
  /// While ticks are pending it waits and runs once they are done.
  Future<void> refresh() async {
    if (_pending > 0) {
      _refreshDue = true;
      return;
    }
    _refreshDue = false;
    _refreshing = true;
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The failure is in `state`, as it was for the first load.
    } finally {
      _refreshing = false;
    }
  }

  void _settled() {
    if (_pending == 0 && ref.mounted) unawaited(refresh());
  }

  /// Ticks [participantId] on, or off again with [undo]. Returns null when
  /// it worked, otherwise why not (the row is back as it was).
  Future<BusCheckinErrorKind?> tick(
    String participantId, {
    bool undo = false,
  }) async {
    final before = state.value;
    if (before == null) return null;
    final previous = before.people.where(
      (person) => person.participantId == participantId,
    );
    if (previous.isEmpty) return null;
    final person = previous.first;
    if (person.checkedIn != undo) return null;

    final delta = undo ? -1 : 1;
    state = AsyncData(
      _with(
        before,
        person.copyWithCheckin(
          checkedIn: !undo,
          at: undo ? null : ref.read(busCheckinClockProvider)(),
          method: undo ? null : BusCheckinMethod.manual,
        ),
        onBoard: before.onBoard + delta,
      ),
    );
    _pending++;
    // A refresh already on its way may land on this row with older data.
    if (_refreshing) _refreshDue = true;
    try {
      final answer = await ref
          .read(busCheckinApiProvider)
          .tick(
            query.slug,
            busId: query.busId,
            leg: query.leg,
            participantId: participantId,
            undo: undo,
          );
      if (!ref.mounted) return null;
      _pending--;
      final current = state.value ?? before;
      state = AsyncData(
        _with(
          current,
          answer.person,
          onBoard: answer.onBoard,
          total: answer.total,
        ),
      );
      _settled();
      return null;
    } on BusCheckinException catch (error) {
      _revert(person);
      return error.kind;
    } catch (_) {
      _revert(person);
      return BusCheckinErrorKind.server;
    }
  }

  /// Puts [person] back. The count follows the rows for now and the server
  /// sets it once nothing is pending.
  void _revert(BusListPerson person) {
    if (!ref.mounted) return;
    _pending--;
    final current = state.value;
    if (current != null) {
      final restored = _with(current, person);
      state = AsyncData(
        _with(
          current,
          person,
          onBoard: restored.people.where((p) => p.checkedIn).length,
        ),
      );
    }
    _refreshDue = true;
    _settled();
  }

  BusList _with(
    BusList list,
    BusListPerson person, {
    int? onBoard,
    int? total,
  }) => BusList(
    busId: list.busId,
    busName: list.busName,
    leg: list.leg,
    departsAt: list.departsAt,
    onBoard: onBoard ?? list.onBoard,
    total: total ?? list.total,
    people: [
      for (final other in list.people)
        other.participantId == person.participantId ? person : other,
    ],
  );
}
