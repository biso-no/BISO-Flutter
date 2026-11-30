import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/models/big_event_view.dart';
import '../../../data/services/big_events_api_client.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_event_screen_providers.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../../widgets/big_events/bus_card.dart';
import '../../widgets/big_events/checklist_card.dart';
import '../../widgets/big_events/contacts_section.dart';
import '../../widgets/big_events/hero.dart';
import '../../widgets/big_events/links_section.dart';
import '../../widgets/big_events/now_next_card.dart';
import '../../widgets/big_events/room_card.dart';
import '../../widgets/big_events/states.dart';
import '../../widgets/big_events/tiles.dart';
import '../../widgets/big_events/updates_card.dart';
import '../../widgets/biso/biso.dart';

/// How many updates the going-home day shows before "See all updates".
const _goingHomeUpdates = 3;

/// A student's big event trip (spec D8, plan A6): the countdown, the bus out
/// and home, the room, Now / Next, today's programme, updates, the checklist,
/// contacts and links, changing with the trip's phase.
///
/// Every state pulls to refresh. A trip saved on the phone shows at once,
/// with when it was saved, while a fetch runs or when one fails; saved on an
/// earlier day, without Now / Next and today's programme.
class BigEventScreen extends ConsumerStatefulWidget {
  const BigEventScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<BigEventScreen> createState() => _BigEventScreenState();
}

class _BigEventScreenState extends ConsumerState<BigEventScreen> {
  /// Whether the last trip shown here has travel, and its name. A trip that
  /// is over comes back as a bare 404, so these pick its words (R25);
  /// "trip" until known.
  bool? _travel;
  String _eventName = '';

  Future<void> _refresh() =>
      ref.read(bigEventViewProvider(widget.slug).notifier).refresh();

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(bigEventsUserIdProvider);
    if (userId == null || userId.isEmpty) {
      // A push tap can cold-start the app here before the session is back.
      // Nothing to fetch until someone is signed in; signing in rebuilds.
      return _statePage(
        ref.watch(bigEventSessionPendingProvider)
            ? null
            : const BigEventSignInState(),
        onRefresh: () async {},
      );
    }
    // `when` with its defaults: after an account switch the provider reloads
    // with the previous account's trip still attached, and that must read as
    // loading, never as data.
    final trip = ref.watch(bigEventViewProvider(widget.slug));
    return trip.when(
      // A saved view comes first while the fetch runs (R6).
      data: (state) =>
          _forState(state, updating: trip.isLoading || state.refreshing),
      loading: () => _statePage(null),
      error: (_, _) => _statePage(BisoErrorState(onRetry: _refresh)),
    );
  }

  Widget _forState(BigEventViewState state, {required bool updating}) {
    final view = state.view;
    if (view != null) {
      _travel = view.event.travel;
      _eventName = view.event.name.trim();
      if (view.phase.phase == BigEventPhase.hidden) {
        return _statePage(BigEventOverState(travel: view.event.travel));
      }
      final now = ref.watch(bigEventsClockProvider)();
      return _tripPage(
        bigEventViewAsOf(view, state.cachedAt, now),
        state.cachedAt,
        updating: updating,
      );
    }
    return _statePage(switch (state.error) {
      BigEventsApiErrorKind.notParticipant => const BigEventNotOnListState(),
      BigEventsApiErrorKind.notFound => BigEventOverState(
        travel: _travel ?? true,
      ),
      _ => BisoErrorState(onRetry: _refresh),
    });
  }

  Widget get _back => BisoBackButton(
    onPressed: () =>
        NavigationUtils.safeGoBack(context, fallbackRoute: '/home'),
  );

  /// "Your trip", or for an event without travel its name (R25).
  String _stateTitle(AppLocalizations l10n) {
    if (_travel != false) return l10n.bigEventTripTitle;
    return _eventName.isEmpty ? l10n.bigEventEventTitle : _eventName;
  }

  /// [body] centred under the header, or the skeleton when null.
  Widget _statePage(Widget? body, {Future<void> Function()? onRefresh}) =>
      BisoPage(
        title: _stateTitle(AppLocalizations.of(context)!),
        largeTitle: false,
        leading: _back,
        onRefresh: onRefresh ?? _refresh,
        slivers: body == null
            ? bigEventLoadingSlivers
            : [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: body),
                ),
              ],
      );

  Widget _tripPage(
    BigEventView view,
    DateTime? savedAt, {
    required bool updating,
  }) => BisoPage(
    title: view.event.name,
    largeTitle: false,
    overImage: true,
    leading: _back,
    onRefresh: _refresh,
    slivers: [
      SliverToBoxAdapter(child: BigEventHero(view: view)),
      if (savedAt != null)
        SliverToBoxAdapter(
          child: BigEventStaleLine(
            savedAt: savedAt,
            updating: updating,
            onRetry: _refresh,
          ),
        ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.list(
          children: [
            for (final block in _blocks(view))
              Padding(padding: const EdgeInsets.only(top: 12), child: block),
          ],
        ),
      ),
    ],
  );

  /// The phase's blocks, in A6's order. A block is left out when the view
  /// has nothing for it, so no gap is left either.
  List<Widget> _blocks(BigEventView view) {
    final l10n = AppLocalizations.of(context)!;
    final slug = widget.slug;
    final buses = view.buses;
    final room = view.room;
    final moment = view.moment;
    final roomBlocks = [
      if (room != null) BigEventRoomCard(room: room),
      if (view.groups.isNotEmpty) BigEventGroupsCard(groups: view.groups),
    ];
    final hasTiles =
        view.programme.isNotEmpty ||
        view.info.isNotEmpty ||
        view.updates.isNotEmpty;
    final tiles = [if (hasTiles) BigEventTiles(slug: slug, view: view)];
    final links = [
      if (view.links.isNotEmpty) BigEventLinksSection(links: view.links),
    ];
    final reference = [
      if (view.contacts.isNotEmpty)
        BigEventContactsSection(contacts: view.contacts),
      ...links,
    ];
    final today = [
      if (moment.today.isNotEmpty) BigEventTodayCard(moment: moment),
    ];
    // Important updates the organizers pinned stay on top, in red, until
    // the trip ends (spec D6, R11); the rest follow in their place.
    final pinned = [
      for (final update in bigEventPinnedUpdates(view.updates))
        BigEventUpdateCard(slug: slug, update: update),
    ];
    final unpinned = bigEventUnpinnedUpdates(view.updates);

    switch (view.phase.phase) {
      case BigEventPhase.before:
        final out = buses.published ? buses.out : null;
        final latest = unpinned.firstOrNull;
        return [
          ...pinned,
          if (out != null)
            BigEventBusCard(bus: out, label: l10n.bigEventBusOut),
          ...roomBlocks,
          if (latest != null)
            BigEventUpdateCard(
              slug: slug,
              update: latest,
              label: l10n.bigEventLatestUpdate,
              seeAll: unpinned.length > 1,
            ),
          if (view.checklist.isNotEmpty)
            BigEventChecklistCard(slug: slug, items: view.checklist),
          ...tiles,
          ...reference,
        ];
      case BigEventPhase.during:
        return [
          ...pinned,
          if (moment.now != null || moment.next != null)
            BigEventNowNextCard(moment: moment),
          ...today,
          ...roomBlocks,
          ...tiles,
          ...reference,
        ];
      case BigEventPhase.goingHome:
        final home = buses.published ? buses.home : null;
        return [
          if (home != null)
            BigEventBusCard(
              bus: home,
              label: l10n.bigEventBusHome,
              emphasis: true,
            ),
          ...pinned,
          ...today,
          if (unpinned.isNotEmpty)
            BigEventUpdatesCard(
              slug: slug,
              updates: unpinned.take(_goingHomeUpdates).toList(),
              seeAll: unpinned.length > _goingHomeUpdates,
            ),
          // The programme and practical info are still wanted on the last
          // day (R15).
          ...tiles,
          ...reference,
        ];
      case BigEventPhase.after:
        return links;
      case BigEventPhase.hidden:
        return const [];
    }
  }
}
