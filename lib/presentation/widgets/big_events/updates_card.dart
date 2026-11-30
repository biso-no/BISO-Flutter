import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/big_event_view.dart';
import '../../../data/services/deep_link_service.dart' show bigEventRouteFor;
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../biso/biso.dart';
import 'card.dart';
import 'format.dart';

/// The organizers' messages on the trip screen: important ones on their own
/// red cards, the latest one before the trip, a few on the going-home day.

/// Important updates the organizers pinned, newest first. They stay on top
/// until the trip ends (spec D6).
List<BigEventUpdate> bigEventPinnedUpdates(List<BigEventUpdate> updates) =>
    _newestFirst(updates.where((u) => u.important && u.pinned));

/// Pinned important updates first, then the rest, newest first.
List<BigEventUpdate> bigEventUpdatesInOrder(List<BigEventUpdate> updates) {
  final pinned = bigEventPinnedUpdates(updates);
  return [
    ...pinned,
    ..._newestFirst(updates.where((u) => !pinned.contains(u))),
  ];
}

/// Every update that isn't a pinned important one, newest first. On the
/// trip screen these come after the pinned ones, as the web splits them.
List<BigEventUpdate> bigEventUnpinnedUpdates(List<BigEventUpdate> updates) =>
    _newestFirst(updates.where((u) => !(u.important && u.pinned)));

List<BigEventUpdate> _newestFirst(Iterable<BigEventUpdate> updates) =>
    [...updates]..sort((a, b) => b.sentAt.compareTo(a.sentAt));

/// One update on its own card: "Important" in red, or [label].
class BigEventUpdateCard extends StatelessWidget {
  const BigEventUpdateCard({
    super.key,
    required this.slug,
    required this.update,
    this.label,
    this.seeAll = false,
  });

  final String slug;
  final BigEventUpdate update;

  /// The label for an update that isn't important.
  final String? label;

  /// Adds a link to every update.
  final bool seeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final important = update.important;
    return BigEventCard(
      label: important
          ? l10n.bigEventImportant
          : (label ?? l10n.bigEventUpdates),
      icon: important
          ? CupertinoIcons.exclamationmark_triangle_fill
          : CupertinoIcons.bell_fill,
      tone: important ? BigEventCardTone.alert : BigEventCardTone.plain,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _UpdateBody(update: update, clamp: !important),
          if (seeAll) _SeeAll(slug: slug),
        ],
      ),
    );
  }
}

/// Several updates on one card.
class BigEventUpdatesCard extends StatelessWidget {
  const BigEventUpdatesCard({
    super.key,
    required this.slug,
    required this.updates,
    this.seeAll = false,
  });

  final String slug;
  final List<BigEventUpdate> updates;

  /// Adds a link to every update, for when some were left out.
  final bool seeAll;

  @override
  Widget build(BuildContext context) {
    if (updates.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    return BigEventCard(
      label: l10n.bigEventUpdates,
      icon: CupertinoIcons.bell_fill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < updates.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: palette.hairline,
                ),
              ),
            if (updates[i].important)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: BigEventLabel(
                  l10n.bigEventImportant,
                  color: palette.error,
                ),
              ),
            _UpdateBody(update: updates[i], clamp: true),
          ],
          if (seeAll) _SeeAll(slug: slug),
        ],
      ),
    );
  }
}

/// The title, the text with its line breaks (plain text, never HTML) and
/// when it was sent.
class _UpdateBody extends ConsumerWidget {
  const _UpdateBody({required this.update, required this.clamp});

  final BigEventUpdate update;

  /// Keeps a long text to a few lines; the updates page shows it all.
  final bool clamp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final now = ref.watch(bigEventsClockProvider)();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (update.title.isNotEmpty)
          Text(
            update.title,
            style: text.titleMedium?.copyWith(
              color: palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (update.body.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              update.body,
              maxLines: clamp ? 4 : null,
              overflow: clamp ? TextOverflow.ellipsis : null,
              style: text.bodyLarge?.copyWith(color: palette.ink),
            ),
          ),
        BigEventMeta(
          bigEventStamp(update.sentAt, now, l10n.localeName),
          top: 6,
        ),
      ],
    );
  }
}

class _SeeAll extends StatelessWidget {
  const _SeeAll({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          textStyle: Theme.of(context).textTheme.titleSmall,
        ),
        onPressed: () => context.push('${bigEventRouteFor(slug)}/updates'),
        child: Text(AppLocalizations.of(context)!.bigEventSeeAllUpdates),
      ),
    ),
  );
}
