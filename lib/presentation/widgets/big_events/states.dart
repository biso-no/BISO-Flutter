import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/oslo_time.dart';
import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../biso/biso.dart';
import 'format.dart';
import 'open_link.dart';

/// What the trip screen shows when it can't show the trip (A7), and the
/// line that says a saved trip is being shown (A5).

/// Where the student connects a ticket to their account: on the web (D11).
final bigEventConnectHelpUri = Uri.parse('https://biso.no/connect/help');

const bigEventLoadingSlivers = [
  SliverToBoxAdapter(child: BisoSkeleton.card()),
  SliverToBoxAdapter(child: BisoSkeleton.rows(count: 4)),
];

/// Signed out: sign in to see the trip.
class BigEventSignInState extends StatelessWidget {
  const BigEventSignInState({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BisoEmptyState(
      icon: CupertinoIcons.person_crop_circle,
      accent: BisoAccent.blue,
      title: l10n.bigEventSignInTitle,
      message: l10n.bigEventSignInBody,
      action: FilledButton(
        onPressed: () => context.go('/auth/login'),
        child: Text(l10n.signInMessage),
      ),
    );
  }
}

/// Signed in, but no ticket on this account: connecting happens on the web.
class BigEventNotOnListState extends ConsumerWidget {
  const BigEventNotOnListState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return BisoEmptyState(
      icon: CupertinoIcons.ticket,
      accent: BisoAccent.blue,
      title: l10n.bigEventNotOnListTitle,
      message: l10n.bigEventNotOnListBody,
      action: FilledButton(
        onPressed: () => openBigEventLink(
          context,
          ref,
          bigEventConnectHelpUri,
          copyText: bigEventConnectHelpUri.toString(),
          copiedMessage: l10n.bigEventCopiedLink,
        ),
        child: Text(l10n.bigEventConnectTicket, textAlign: TextAlign.center),
      ),
    );
  }
}

/// The trip is over, or was never there. Neutral words for an event without
/// travel (R25).
class BigEventOverState extends StatelessWidget {
  const BigEventOverState({super.key, required this.travel});

  final bool travel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BisoEmptyState(
      icon: CupertinoIcons.calendar_badge_minus,
      title: travel ? l10n.bigEventOver : l10n.bigEventOverEvent,
    );
  }
}

/// [view] as it can be shown at [now]. One saved ([savedAt]) on an earlier
/// Oslo day leaves out Now / Next and today's programme: the server worked
/// them out for the day it was saved.
BigEventView bigEventViewAsOf(
  BigEventView view,
  DateTime? savedAt,
  DateTime now,
) {
  if (savedAt == null ||
      !osloCalendarDay(savedAt.toUtc()).isBefore(osloToday(now))) {
    return view;
  }
  return BigEventView(
    event: view.event,
    phase: view.phase,
    me: view.me,
    buses: view.buses,
    room: view.room,
    groups: view.groups,
    programme: view.programme,
    checklist: view.checklist,
    info: view.info,
    contacts: view.contacts,
    links: view.links,
    updates: view.updates,
  );
}

/// A saved trip on screen: when it was saved, and a way to try again. While
/// a fetch runs, it says so instead.
class BigEventStaleLine extends ConsumerWidget {
  const BigEventStaleLine({
    super.key,
    required this.savedAt,
    required this.updating,
    required this.onRetry,
  });

  final DateTime savedAt;
  final bool updating;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final now = ref.watch(bigEventsClockProvider)();
    final saved = l10n.bigEventLastUpdated(
      bigEventStamp(savedAt, now, l10n.localeName),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: Row(
            children: [
              Icon(
                updating
                    ? CupertinoIcons.arrow_clockwise
                    : CupertinoIcons.wifi_slash,
                size: 18,
                color: palette.muted,
              ),
              const SizedBox(width: 10),
              // The action goes under the words when both don't fit.
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          updating
                              ? '$saved · ${l10n.bigEventUpdating}'
                              : saved,
                          style: text.bodyMedium?.copyWith(
                            color: palette.muted,
                          ),
                        ),
                      ),
                    ),
                    if (updating)
                      const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator.adaptive(
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    else
                      TextButton(
                        onPressed: () => unawaited(onRetry()),
                        child: Text(l10n.tryAgainMessage),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
