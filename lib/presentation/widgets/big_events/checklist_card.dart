import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_event_checklist_provider.dart';
import '../biso/biso.dart';
import 'card.dart';

/// "Before you go": the organizers' list, ticked on this phone (A8).
///
/// Automatic items ("Ticket connected to the app", "Membership valid") show
/// what the server knows and can't be tapped. Ticks for items the event no
/// longer lists are ignored: only the view's items are shown and counted.
class BigEventChecklistCard extends ConsumerWidget {
  const BigEventChecklistCard({
    super.key,
    required this.slug,
    required this.items,
  });

  final String slug;
  final List<BigEventChecklistItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final ticks = ref.watch(bigEventChecklistProvider(slug));
    bool done(BigEventChecklistItem item) =>
        item.auto != null ? item.done == true : ticks.contains(item.id);
    final count = items.where(done).length;

    return BigEventCard(
      label: l10n.bigEventChecklist,
      icon: CupertinoIcons.checkmark_seal,
      trailing: Text(
        l10n.bigEventChecklistProgress(count, items.length),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: count == items.length ? palette.success : palette.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
      rows: [
        for (final item in items)
          _ChecklistRow(
            text: item.text,
            done: done(item),
            automatic: item.auto != null,
            onTap: item.auto != null
                ? null
                : () => ref
                      .read(bigEventChecklistProvider(slug).notifier)
                      .toggle(item.id),
          ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.text,
    required this.done,
    required this.automatic,
    required this.onTap,
  });

  final String text;
  final bool done;
  final bool automatic;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return Semantics(
      checked: done,
      enabled: !automatic,
      child: BisoListRow(
        leading: Icon(
          done ? CupertinoIcons.checkmark_square_fill : CupertinoIcons.square,
          size: 28,
          color: done ? palette.success : palette.muted,
        ),
        title: text,
        titleMaxLines: 4,
        muted: done && !automatic,
        subtitle: automatic
            ? AppLocalizations.of(context)!.bigEventChecklistAutomatic
            : null,
        showChevron: false,
        onTap: onTap,
      ),
    );
  }
}
