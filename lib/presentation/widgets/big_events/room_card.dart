import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'card.dart';
import 'format.dart';

/// "Your room", with the number once it is set, and the roommates by name.
///
/// Never the room's own name: imported rooms are named after the person who
/// bought them (Stage 4 ruling R24).
class BigEventRoomCard extends StatelessWidget {
  const BigEventRoomCard({super.key, required this.room});

  final BigEventRoom room;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final number = room.number?.trim() ?? '';
    final roommates = room.roommates;
    return BigEventCard(
      label: l10n.bigEventRoom,
      icon: CupertinoIcons.bed_double,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (number.isNotEmpty)
            Text(
              l10n.bigEventRoomNumber(number),
              style: text.titleLarge?.copyWith(color: palette.ink),
            ),
          if (roommates.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: number.isEmpty ? 0 : 4),
              child: Text(
                l10n.bigEventRoommates(bigEventNames(roommates, l10n)),
                style: text.bodyLarge?.copyWith(color: palette.ink),
              ),
            ),
          if (number.isEmpty)
            BigEventMeta(
              l10n.bigEventRoomNumberLater,
              top: roommates.isEmpty ? 0 : 4,
            ),
        ],
      ),
    );
  }
}

/// My groups: a buddy group with its members' names, a team or another
/// group by its name. Shown with the room, as the web does.
class BigEventGroupsCard extends StatelessWidget {
  const BigEventGroupsCard({super.key, required this.groups});

  final List<BigEventGroup> groups;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    return BigEventCard(
      label: l10n.bigEventGroups,
      icon: CupertinoIcons.person_3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < groups.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    groups[i].name,
                    style: text.titleMedium?.copyWith(
                      color: palette.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  BigEventMeta(
                    [
                      _kind(groups[i].kind, l10n),
                      if (groups[i].members.isNotEmpty)
                        bigEventNames(groups[i].members, l10n),
                    ].join(' · '),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static String _kind(BigEventGroupKind kind, AppLocalizations l10n) =>
      switch (kind) {
        BigEventGroupKind.buddy => l10n.bigEventGroupBuddy,
        BigEventGroupKind.team => l10n.bigEventGroupTeam,
        BigEventGroupKind.other => l10n.bigEventGroupOther,
      };
}
