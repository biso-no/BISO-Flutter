import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'card.dart';
import 'format.dart';
import 'open_link.dart';

/// The organizers' contacts, emergency ones first. The number calls and the
/// address opens the mail app.
class BigEventContactsSection extends StatelessWidget {
  const BigEventContactsSection({super.key, required this.contacts});

  final List<BigEventContact> contacts;

  @override
  Widget build(BuildContext context) {
    if (contacts.isEmpty) return const SizedBox.shrink();
    final ordered = [
      ...contacts.where((c) => c.emergency),
      ...contacts.where((c) => !c.emergency),
    ];
    return BisoSection(
      title: AppLocalizations.of(context)!.bigEventContacts,
      padding: const EdgeInsets.only(top: 16),
      child: BisoListGroup(
        children: [
          for (final contact in ordered) _ContactRow(contact: contact),
        ],
      ),
    );
  }
}

class _ContactRow extends ConsumerWidget {
  const _ContactRow({required this.contact});

  final BigEventContact contact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final palette = BisoPalette.of(context);
    final name = contact.name.isEmpty ? (contact.role ?? '') : contact.name;
    final role = contact.name.isEmpty ? null : contact.role;
    final phone = contact.phone?.trim() ?? '';
    final email = contact.email?.trim() ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          contact.emergency
              ? const BigEventGlyph(
                  icon: CupertinoIcons.exclamationmark_shield_fill,
                  alert: true,
                  size: 32,
                )
              : const BisoIconTile(
                  icon: CupertinoIcons.person_fill,
                  accent: BisoAccent.teal,
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: text.titleMedium?.copyWith(color: palette.ink),
                    ),
                    if (contact.emergency)
                      _EmergencyBadge(l10n.bigEventEmergency),
                  ],
                ),
                if (role != null && role.isNotEmpty) BigEventMeta(role),
                if (phone.isNotEmpty || email.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (phone.isNotEmpty)
                          BigEventPill(
                            icon: CupertinoIcons.phone_fill,
                            label: phone,
                            onPressed: () => openBigEventLink(
                              context,
                              ref,
                              bigEventTelUri(phone),
                              copyText: phone,
                              copiedMessage: l10n.bigEventCopiedPhone,
                            ),
                          ),
                        if (email.isNotEmpty)
                          BigEventPill(
                            icon: CupertinoIcons.envelope,
                            label: email,
                            onPressed: () => openBigEventLink(
                              context,
                              ref,
                              bigEventMailUri(email),
                              copyText: email,
                              copiedMessage: l10n.bigEventCopiedEmail,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Emergency": status red, on a tint of it.
class _EmergencyBadge extends StatelessWidget {
  const _EmergencyBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = BisoPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: palette.error, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
