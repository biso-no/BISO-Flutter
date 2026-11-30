import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import '../member_pass/member_pass_row.dart' show memberPassPath;
import 'card.dart';
import 'format.dart';
import 'links_section.dart';

/// My bus on one leg: when it leaves, where to meet, the bus contact to call,
/// the map, and the member pass to show when boarding.
class BigEventBusCard extends ConsumerWidget {
  const BigEventBusCard({
    super.key,
    required this.bus,
    required this.label,
    this.emphasis = false,
  });

  final BigEventBus bus;
  final String label;

  /// The bus home on the going-home day.
  final bool emphasis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final departsAt = bus.departsAt;
    final meetingPoint = bus.meetingPoint;
    final arrivalNote = bus.arrivalNote;
    final contactName = bus.contactName;
    final contactPhone = bus.contactPhone;
    final map = bigEventWebUri(bus.mapsUrl);

    return BigEventCard(
      label: label,
      icon: CupertinoIcons.bus,
      tone: emphasis ? BigEventCardTone.emphasis : BigEventCardTone.plain,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(bus.name, style: text.titleLarge?.copyWith(color: palette.ink)),
          if (departsAt != null)
            _Line(
              icon: CupertinoIcons.clock,
              text: l10n.bigEventDeparts(
                bigEventDayAndTime(departsAt, l10n.localeName),
              ),
              strong: true,
            ),
          if (meetingPoint != null && meetingPoint.isNotEmpty)
            _Line(
              icon: CupertinoIcons.location_solid,
              text: l10n.bigEventMeetingPoint(meetingPoint),
            ),
          if (arrivalNote != null && arrivalNote.isNotEmpty)
            _Line(icon: CupertinoIcons.flag, text: arrivalNote),
          if (contactName != null || contactPhone != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (contactName != null && contactName.isNotEmpty)
                    Text(
                      l10n.bigEventBusContact(contactName),
                      style: text.bodyMedium?.copyWith(color: palette.muted),
                    ),
                  if (contactPhone != null && contactPhone.isNotEmpty)
                    BigEventPill(
                      icon: CupertinoIcons.phone_fill,
                      label: contactPhone,
                      onPressed: () => openBigEventLink(
                        context,
                        ref,
                        bigEventTelUri(contactPhone),
                        copyText: contactPhone,
                        copiedMessage: l10n.bigEventCopiedPhone,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: () => context.push(memberPassPath),
                icon: const Icon(CupertinoIcons.qrcode, size: 18),
                label: Text(l10n.bigEventShowPass),
              ),
              if (map != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  onPressed: () => openBigEventLink(
                    context,
                    ref,
                    map,
                    copyText: map.toString(),
                    copiedMessage: l10n.bigEventCopiedLink,
                  ),
                  icon: const Icon(CupertinoIcons.map, size: 18),
                  label: Text(l10n.bigEventOpenMap),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One line of the itinerary, with its glyph.
class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    final style = Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 16, color: palette.muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: strong
                  ? style?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    )
                  : style?.copyWith(color: palette.muted),
            ),
          ),
        ],
      ),
    );
  }
}
