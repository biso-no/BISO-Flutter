import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_events_providers.dart';
import '../../widgets/big_events/card.dart';
import '../../widgets/big_events/format.dart';
import '../../widgets/big_events/sub_page.dart';
import '../../widgets/big_events/updates_card.dart';
import '../../widgets/biso/biso.dart';

/// Every update from the organizers, newest first, with the pinned important
/// ones on top. The text is plain, its line breaks kept.
class BigEventUpdatesScreen extends StatelessWidget {
  const BigEventUpdatesScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BigEventSubPage(
      slug: slug,
      title: l10n.bigEventUpdates,
      builder: (context, view) {
        final updates = bigEventUpdatesInOrder(view.updates);
        if (updates.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: BisoEmptyState(
                  icon: CupertinoIcons.bell,
                  title: l10n.bigEventUpdatesEmpty,
                ),
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverList.separated(
              itemCount: updates.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _UpdateTile(update: updates[i]),
            ),
          ),
        ];
      },
    );
  }
}

class _UpdateTile extends ConsumerWidget {
  const _UpdateTile({required this.update});

  final BigEventUpdate update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final now = ref.watch(bigEventsClockProvider)();
    final important = update.important;
    return Material(
      color: important
          ? Color.alphaBlend(
              palette.error.withValues(alpha: 0.07),
              palette.surface,
            )
          : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: important
            ? BorderSide(color: palette.error.withValues(alpha: 0.35))
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (important || update.automatic)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(
                  spacing: 12,
                  children: [
                    if (important)
                      BigEventLabel(
                        l10n.bigEventImportant,
                        color: palette.error,
                      ),
                    if (update.automatic)
                      BigEventLabel(l10n.bigEventChecklistAutomatic),
                  ],
                ),
              ),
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
                  style: text.bodyLarge?.copyWith(color: palette.ink),
                ),
              ),
            BigEventMeta(
              bigEventStamp(update.sentAt, now, l10n.localeName),
              top: 6,
            ),
          ],
        ),
      ),
    );
  }
}
