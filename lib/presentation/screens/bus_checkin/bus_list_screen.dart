import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../data/models/bus_checkin.dart';
import '../../../data/services/bus_checkin_api_client.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../../../providers/bus_checkin/bus_checkin_providers.dart';
import '../../../providers/bus_checkin/bus_list_provider.dart';
import '../../widgets/biso/biso.dart';
import '../../widgets/big_events/format.dart';
import '../../widgets/bus_checkin/bus_list_header.dart';
import '../../widgets/bus_checkin/bus_list_rows.dart';
import '../../widgets/bus_checkin/scan_states.dart' show BusCheckinClosedPage;
import 'bus_checkin_route.dart';

/// More people on board than this and their section starts collapsed.
const _collapseOnBoardAbove = 10;

/// The chosen bus's list on the chosen leg (B4): who is missing first, with
/// a way to call them and to check them in by hand, then who is on board.
/// Pull to refresh; it also loads on opening, after each tick and when the
/// app comes back to the front.
class BusListScreen extends ConsumerStatefulWidget {
  const BusListScreen({super.key});

  @override
  ConsumerState<BusListScreen> createState() => _BusListScreenState();
}

class _BusListScreenState extends ConsumerState<BusListScreen> {
  /// The helper's choice for the on-board section; null follows its size.
  bool? _onBoardOpen;
  BusCheckinCloseReason? _closed;
  bool _sentBack = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshOnResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  static BusListQuery _queryOf(BusCheckinSelection selection) =>
      (slug: selection.slug, busId: selection.bus.id, leg: selection.leg.name);

  /// Back in front, the list may be stale (others scan at the same door).
  /// The refresh waits while ticks are pending, as every refresh does.
  void _refreshOnResume() {
    final selection = ref.read(busCheckinSelectionProvider);
    if (_closed != null || selection == null) return;
    unawaited(
      ref.read(busListProvider(_queryOf(selection)).notifier).refresh(),
    );
  }

  void _leave() => context.go('/explore');

  void _close(BusCheckinCloseReason reason) {
    if (_closed != null) return;
    setState(() => _closed = reason);
    if (reason == BusCheckinCloseReason.noAccess) _recheckAccess();
  }

  void _recheckAccess() => unawaited(
    ref.read(busCheckinAccessProvider.notifier).ensureFresh(force: true),
  );

  void _backToBuses() {
    if (_sentBack) return;
    _sentBack = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NavigationUtils.safeGoBack(context, fallbackRoute: busCheckinPath);
    });
  }

  void _onListChanged(AsyncValue<BusList>? _, AsyncValue<BusList> next) {
    final list = next.value;
    if (list != null) {
      ref
          .read(busCheckinControllerProvider.notifier)
          .setCount(BusCheckinCount(onBoard: list.onBoard, total: list.total));
    }
    final error = next.error;
    if (error is BusCheckinException) {
      switch (error.kind) {
        case BusCheckinErrorKind.noAccess || BusCheckinErrorKind.notFound:
          _close(BusCheckinCloseReason.noAccess);
        case BusCheckinErrorKind.notConfigured:
          _close(BusCheckinCloseReason.notReady);
        case BusCheckinErrorKind.unauthorized:
          _recheckAccess();
        default:
          break;
      }
    }
    // A refresh that failed under a list already showing keeps the list, so
    // say so.
    if (next.hasError && next.hasValue && !next.isLoading && _closed == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _errorText(l10n, error) ?? l10n.somethingWentWrongMessage,
            ),
          ),
        );
    }
  }

  Future<void> _tick(
    BusListQuery query,
    BusListPerson person, {
    required bool undo,
  }) async {
    final notifier = ref.read(busListProvider(query).notifier);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failure = await notifier.tick(person.participantId, undo: undo);
    if (!mounted || failure == null) return;
    switch (failure) {
      case BusCheckinErrorKind.noAccess || BusCheckinErrorKind.notFound:
        _close(BusCheckinCloseReason.noAccess);
        return;
      case BusCheckinErrorKind.notConfigured:
        _close(BusCheckinCloseReason.notReady);
        return;
      case BusCheckinErrorKind.unauthorized:
        _recheckAccess();
      case BusCheckinErrorKind.notOnBus:
        unawaited(notifier.refresh());
      default:
        break;
    }
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            undo
                ? l10n.busCheckinUndoFailed(person.name)
                : l10n.busCheckinTickFailed(person.name),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final closed = _closed;
    if (closed != null) {
      return BusCheckinClosedPage(reason: closed, onClose: _leave);
    }

    final selection = ref.watch(busCheckinSelectionProvider);
    if (selection == null) {
      // Not known yet while access and the remembered bus load. Once they
      // have, no access ends here, as on the scanner, and a bus that is
      // gone sends the helper back to choose again.
      final access = ref.watch(busCheckinAccessProvider).value;
      final known =
          access != null && ref.watch(busCheckinChoiceProvider).hasValue;
      if (access is BusCheckinDenied) {
        return BusCheckinClosedPage(
          reason: BusCheckinCloseReason.noAccess,
          onClose: _leave,
        );
      }
      if (access is BusCheckinNotConfigured) {
        return BusCheckinClosedPage(
          reason: BusCheckinCloseReason.notReady,
          onClose: _leave,
        );
      }
      if (known) _backToBuses();
      return _page(l10n, const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ]);
    }
    final query = _queryOf(selection);
    ref.listen(busListProvider(query), _onListChanged);
    final async = ref.watch(busListProvider(query));
    final list = async.value;
    if (list == null) {
      return _page(l10n, [
        SliverToBoxAdapter(
          child: async.hasError
              ? BisoErrorState(
                  message: _errorText(l10n, async.error),
                  onRetry: () => unawaited(
                    ref.read(busListProvider(query).notifier).refresh(),
                  ),
                )
              : const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: BisoSkeleton.rows(),
                ),
        ),
      ]);
    }
    return _page(
      l10n,
      _slivers(l10n, selection, query, list),
      onRefresh: () => ref.read(busListProvider(query).notifier).refresh(),
    );
  }

  String? _errorText(AppLocalizations l10n, Object? error) =>
      error is BusCheckinException && error.kind == BusCheckinErrorKind.network
      ? l10n.busCheckinNoConnection
      : null;

  Widget _page(
    AppLocalizations l10n,
    List<Widget> slivers, {
    Future<void> Function()? onRefresh,
  }) => BisoPage(
    title: l10n.busCheckinTitle,
    largeTitle: false,
    leading: BisoBackButton(
      onPressed: () => NavigationUtils.safeGoBack(
        context,
        fallbackRoute: busCheckinScanPath,
      ),
    ),
    onRefresh: onRefresh,
    slivers: slivers,
  );

  List<Widget> _slivers(
    AppLocalizations l10n,
    BusCheckinSelection selection,
    BusListQuery query,
    BusList list,
  ) {
    final missing = [
      for (final person in list.people)
        if (!person.checkedIn) person,
    ];
    final onBoard = [
      for (final person in list.people)
        if (person.checkedIn) person,
    ];
    final departs =
        list.departsAt ??
        (selection.leg == BusCheckinLeg.home
            ? selection.bus.homeDepartsAt
            : selection.bus.outDepartsAt);
    final leg = switch (selection.leg) {
      BusCheckinLeg.out => l10n.busCheckinLegOut,
      BusCheckinLeg.home => l10n.busCheckinLegHome,
    };
    final subtitle = [
      selection.bus.name,
      leg,
      if (departs != null)
        bigEventDayAndTime(departs, Localizations.localeOf(context).toString()),
    ].join(' · ');
    final open = _onBoardOpen ?? onBoard.length <= _collapseOnBoardAbove;
    final home = selection.leg == BusCheckinLeg.home;

    return [
      SliverToBoxAdapter(
        child: BusListHeader(
          subtitle: subtitle,
          onBoard: list.onBoard,
          total: list.total,
        ),
      ),
      if (list.people.isEmpty)
        SliverToBoxAdapter(
          child: BisoEmptyState(
            icon: CupertinoIcons.person_2,
            title: l10n.busCheckinListEmpty,
          ),
        ),
      if (missing.isNotEmpty)
        SliverToBoxAdapter(
          child: BisoSection(
            title: l10n.busCheckinMissing(missing.length),
            child: BisoListGroup(
              dividerIndent: 16,
              children: [
                for (final person in missing)
                  MissingPersonRow(
                    key: ValueKey(person.participantId),
                    person: person,
                    showRodeOut: home,
                    onCheckIn: () =>
                        unawaited(_tick(query, person, undo: false)),
                  ),
              ],
            ),
          ),
        ),
      if (onBoard.isNotEmpty)
        SliverToBoxAdapter(
          child: BisoSection(
            title: l10n.busCheckinOnBoardSection(onBoard.length),
            action: onBoard.length > _collapseOnBoardAbove
                ? TextButton(
                    onPressed: () => setState(() => _onBoardOpen = !open),
                    child: Text(
                      open ? l10n.busCheckinHide : l10n.busCheckinShow,
                    ),
                  )
                : null,
            child: open
                ? BisoListGroup(
                    dividerIndent: 16,
                    children: [
                      for (final person in onBoard)
                        OnBoardPersonRow(
                          key: ValueKey(person.participantId),
                          person: person,
                          onUndo: () =>
                              unawaited(_tick(query, person, undo: true)),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}
