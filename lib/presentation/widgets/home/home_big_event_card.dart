import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/oslo_time.dart';
import '../../../data/models/big_event_view.dart';
import '../../../data/services/deep_link_service.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../biso/biso.dart';

/// Text on navy, in both themes.
const _onDeep = Colors.white;

/// The cards Home shows: my big events that aren't hidden, by start date.
/// Home reads it to know whether the card has already cleared the header.
final homeBigEventCardsProvider = Provider.autoDispose<List<BigEventSummary>>((
  ref,
) {
  final events = ref.watch(myBigEventsProvider).value ?? const [];
  return [
    for (final event in events)
      if (event.phase != BigEventPhase.hidden) event,
  ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
});

/// The big events the signed-in student is in, pinned to the top of Home as
/// a navy card each ("Winter Games · 10 days to go"), as a sliver. Takes no
/// height while loading, signed out, empty, or on an error with no list
/// saved, so Home never jumps over a trip. Offline it shows the list saved
/// last time: the card is the way into the trip (R14).
///
/// The count is read from the server's answer, so the list is fetched again
/// whenever the app comes back to the front.
class HomeBigEventCards extends ConsumerStatefulWidget {
  const HomeBigEventCards({super.key});

  @override
  ConsumerState<HomeBigEventCards> createState() => _HomeBigEventCardsState();
}

class _HomeBigEventCardsState extends ConsumerState<HomeBigEventCards> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(myBigEventsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = ref.watch(homeBigEventCardsProvider);
    if (shown.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    // The page is full bleed under the header, so clear it here.
    final top = MediaQuery.paddingOf(context).top + kBisoHeaderHeight;
    // "Day N of M" is read from the clock at build: it rolls over when Home
    // rebuilds or the app resumes, not at midnight.
    final now = ref.watch(bigEventsClockProvider)();
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, top + 8, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final event in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _BigEventCard(event: event, now: now),
              ),
          ],
        ),
      ),
    );
  }
}

/// The line for the phase, or null when there is nothing true to say.
String? bigEventCardLine(
  BigEventSummary event,
  AppLocalizations l10n,
  DateTime now,
) {
  switch (event.phase) {
    case BigEventPhase.before:
      final days = event.daysToGo;
      return days == null
          ? event.name
          : '${event.name} · ${l10n.bigEventDaysToGo(days)}';
    case BigEventPhase.during:
      final start = osloCalendarDay(event.startsAt);
      final total = osloCalendarDay(event.endsAt).difference(start).inDays + 1;
      if (total < 1) return event.name;
      final day = (osloToday(now).difference(start).inDays + 1).clamp(1, total);
      return '${event.name} · ${l10n.bigEventDayOf(day, total)}';
    case BigEventPhase.goingHome:
      return '${event.name} · ${l10n.bigEventHomeGoingHome}';
    case BigEventPhase.after:
      return '${event.name} · ${l10n.bigEventThanks}';
    case BigEventPhase.hidden:
      return null;
  }
}

class _BigEventCard extends StatelessWidget {
  const _BigEventCard({required this.event, required this.now});

  final BigEventSummary event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final text = Theme.of(context).textTheme;
    final line = bigEventCardLine(event, l10n, now);
    if (line == null) return const SizedBox.shrink();

    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      label: line,
      excludeSemantics: true,
      child: Material(
        color: palette.deep,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.deepEdge),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => context.push(bigEventRouteFor(event.slug)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Icon(CupertinoIcons.flag_fill, size: 22, color: palette.sky),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      line,
                      style: text.titleMedium?.copyWith(color: _onDeep),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: _onDeep.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
