import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/oslo_time.dart';
import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../widgets/big_events/format.dart';
import '../../widgets/big_events/sub_page.dart';
import '../../widgets/biso/biso.dart';

/// The whole programme, a card for each Oslo day. The item on now (from the
/// view's `moment`) is marked, and one that runs past midnight shows both
/// days.
class BigEventProgrammeScreen extends StatelessWidget {
  const BigEventProgrammeScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BigEventSubPage(
      slug: slug,
      title: l10n.bigEventProgramme,
      builder: (context, view) {
        if (view.programme.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: BisoEmptyState(
                  icon: CupertinoIcons.calendar,
                  title: l10n.bigEventProgrammeEmpty,
                ),
              ),
            ),
          ];
        }
        final days = _byDay(view.programme);
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.list(
              children: [
                for (final MapEntry(key: day, value: items) in days.entries)
                  _DayCard(day: day, items: items, nowId: view.moment.now?.id),
              ],
            ),
          ),
        ];
      },
    );
  }

  /// The items in time order, under the Oslo day they start on.
  static Map<DateTime, List<BigEventProgrammeItem>> _byDay(
    List<BigEventProgrammeItem> items,
  ) {
    final sorted = [...items]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final days = <DateTime, List<BigEventProgrammeItem>>{};
    for (final item in sorted) {
      days.putIfAbsent(osloCalendarDay(item.startsAt), () => []).add(item);
    }
    return days;
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.items, required this.nowId});

  final DateTime day;
  final List<BigEventProgrammeItem> items;
  final String? nowId;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!.localeName;
    final palette = BisoPalette.of(context);
    // "søndag 24. januar" / "Sunday 24 January".
    final heading = DateFormat(
      locale == 'no' ? 'EEEE d. MMMM' : 'EEEE d MMMM',
      locale,
    ).format(day);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Semantics(
              header: true,
              child: Text(
                heading,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: palette.ink),
              ),
            ),
          ),
          Material(
            color: palette.surface,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const BisoRowDivider(indent: 16),
                  _ItemRow(item: items[i], isNow: items[i].id == nowId),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.isNow});

  final BigEventProgrammeItem item;
  final bool isNow;

  /// `14:00`, `14:00 – 15:30`, or both days when it ends on a later one.
  String _when(String locale) {
    final start = bigEventTime(item.startsAt);
    final end = item.endsAt;
    if (end == null) return start;
    if (osloCalendarDay(end) == osloCalendarDay(item.startsAt)) {
      return '$start – ${bigEventTime(end)}';
    }
    return '${bigEventDayAndTime(item.startsAt, locale)} – '
        '${bigEventDayAndTime(end, locale)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final place = item.place;
    final note = item.note;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  _when(l10n.localeName),
                  style: text.bodyMedium?.copyWith(color: palette.muted),
                ),
              ),
              if (isNow) ...[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.ink,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text(
                      l10n.bigEventNow,
                      style: text.labelMedium?.copyWith(
                        color: palette.surface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.title,
            style: text.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (place != null && place.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                place,
                style: text.bodyMedium?.copyWith(color: palette.muted),
              ),
            ),
          if (note != null && note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                note,
                style: text.bodyMedium?.copyWith(color: palette.ink),
              ),
            ),
        ],
      ),
    );
  }
}
