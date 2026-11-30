import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'card.dart';
import 'format.dart';

/// The programme as it happens: what's on now and what's next, and today's
/// list. Both come from the view's `moment`, worked out by the server.

/// What's on now and what's next. Nothing when neither is set.
class BigEventNowNextCard extends StatelessWidget {
  const BigEventNowNextCard({super.key, required this.moment});

  final BigEventMoment moment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final now = moment.now;
    final next = moment.next;
    if (now == null && next == null) return const SizedBox.shrink();

    final nextBlock = next == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                next.title,
                style: text.titleMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              BigEventMeta(
                [
                  ?next.place,
                  if (moment.today.any((item) => item.id == next.id))
                    bigEventTime(next.startsAt)
                  else
                    bigEventDayAndTime(next.startsAt, l10n.localeName),
                ].join(' · '),
              ),
            ],
          );

    return BigEventCard(
      label: now != null ? l10n.bigEventNow : l10n.bigEventNext,
      icon: CupertinoIcons.clock,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (now != null) ...[
            Text(
              now.title,
              style: text.titleLarge?.copyWith(color: palette.ink),
            ),
            if (_nowMeta(now, l10n) case final meta?) BigEventMeta(meta),
            if (nextBlock != null) ...[
              const SizedBox(height: 14),
              Divider(height: 1, thickness: 0.5, color: palette.hairline),
              const SizedBox(height: 12),
              BigEventLabel(l10n.bigEventNext),
              const SizedBox(height: 4),
              nextBlock,
            ],
          ] else
            ?nextBlock,
        ],
      ),
    );
  }

  static String? _nowMeta(BigEventProgrammeItem now, AppLocalizations l10n) {
    final endsAt = now.endsAt;
    final parts = [
      ?now.place,
      if (endsAt != null) l10n.bigEventUntil(bigEventTime(endsAt)),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}

enum _ItemState { past, now, later }

/// Today's programme. An item has started when it starts before the next
/// one does (`next` is the first item still to come), as on the web, so no
/// clock is read here.
class BigEventTodayCard extends StatelessWidget {
  const BigEventTodayCard({super.key, required this.moment});

  final BigEventMoment moment;

  _ItemState _stateOf(BigEventProgrammeItem item) {
    if (item.id == moment.now?.id) return _ItemState.now;
    final next = moment.next;
    final started = next == null || item.startsAt.isBefore(next.startsAt);
    return started ? _ItemState.past : _ItemState.later;
  }

  @override
  Widget build(BuildContext context) {
    if (moment.today.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    return BigEventCard(
      label: l10n.bigEventToday,
      icon: CupertinoIcons.calendar_today,
      child: Column(
        children: [
          for (var i = 0; i < moment.today.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 0.5, color: palette.hairline),
            _TodayRow(
              item: moment.today[i],
              state: _stateOf(moment.today[i]),
              text: text,
              palette: palette,
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({
    required this.item,
    required this.state,
    required this.text,
    required this.palette,
  });

  final BigEventProgrammeItem item;
  final _ItemState state;
  final TextTheme text;
  final BisoPalette palette;

  @override
  Widget build(BuildContext context) {
    final isNow = state == _ItemState.now;
    final color = switch (state) {
      _ItemState.past => palette.muted,
      _ItemState.now => palette.link,
      _ItemState.later => palette.ink,
    };
    final weight = isNow ? FontWeight.w600 : FontWeight.w400;
    return Semantics(
      selected: isNow,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 14,
              child: isNow
                  ? Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: palette.link,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            Text(
              bigEventTime(item.startsAt),
              style: text.bodyLarge?.copyWith(
                color: color,
                fontWeight: weight,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: item.title,
                  style: TextStyle(
                    color: state == _ItemState.past
                        ? palette.muted
                        : palette.ink,
                    fontWeight: weight,
                  ),
                  children: [
                    if (item.place case final place? when place.isNotEmpty)
                      TextSpan(
                        text: ' · $place',
                        style: TextStyle(
                          color: palette.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                style: text.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
