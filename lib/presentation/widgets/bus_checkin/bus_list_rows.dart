import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/biso_colors.dart';
import '../../../data/models/bus_checkin.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../big_events/format.dart';
import '../big_events/open_link.dart';

/// Someone not on board yet: a way to call them, and "Check in" for a person
/// with no pass. [showRodeOut] flags those who rode out, on the way home.
class MissingPersonRow extends ConsumerWidget {
  const MissingPersonRow({
    super.key,
    required this.person,
    required this.showRodeOut,
    required this.onCheckIn,
  });

  final BusListPerson person;
  final bool showRodeOut;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final text = Theme.of(context).textTheme;
    final phone = person.phone;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: text.titleMedium?.copyWith(color: palette.ink),
                ),
                if (showRodeOut && person.rodeOut) ...[
                  const SizedBox(height: 4),
                  _Badge(label: l10n.busCheckinRodeOut),
                ],
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonal(
                    onPressed: onCheckIn,
                    child: Text(
                      l10n.busCheckinCheckIn,
                      semanticsLabel: l10n.busCheckinCheckInPerson(person.name),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (phone != null && phone.trim().isNotEmpty)
            IconButton(
              tooltip: l10n.busCheckinCall(person.name),
              onPressed: () => openBigEventLink(
                context,
                ref,
                bigEventTelUri(phone),
                copyText: phone,
                copiedMessage: l10n.bigEventCopiedPhone,
              ),
              icon: Icon(CupertinoIcons.phone, color: palette.link),
            ),
        ],
      ),
    );
  }
}

/// Someone on board, with when and how, and "Undo".
class OnBoardPersonRow extends StatelessWidget {
  const OnBoardPersonRow({
    super.key,
    required this.person,
    required this.onUndo,
  });

  final BusListPerson person;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final text = Theme.of(context).textTheme;
    final at = person.at;
    final detail = at == null
        ? null
        : switch (person.method) {
            BusCheckinMethod.manual => l10n.busCheckinManualAt(
              bigEventTime(at),
            ),
            _ => l10n.busCheckinScannedAt(bigEventTime(at)),
          };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: text.titleMedium?.copyWith(color: palette.ink),
                ),
                if (detail != null)
                  Text(
                    detail,
                    style: text.bodyMedium?.copyWith(color: palette.muted),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: onUndo,
            child: Text(
              l10n.busCheckinUndo,
              semanticsLabel: l10n.busCheckinUndoPerson(person.name),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: palette.ink),
        ),
      ),
    );
  }
}
