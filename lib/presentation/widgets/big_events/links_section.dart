import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../biso/biso.dart';
import 'format.dart';
import 'open_link.dart';

/// The organizers' links (feedback form, ski rental…), each opened in the
/// browser, the mail app or the phone.
class BigEventLinksSection extends ConsumerWidget {
  const BigEventLinksSection({super.key, required this.links});

  final List<BigEventLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final shown = [
      for (final link in links)
        if (bigEventLinkUri(link.url) case final uri?) (link: link, uri: uri),
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    return BisoSection(
      title: l10n.bigEventLinks,
      padding: const EdgeInsets.only(top: 16),
      child: BisoListGroup(
        dividerIndent: 60,
        children: [
          for (final (:link, :uri) in shown)
            BisoListRow(
              leading: BisoIconTile(icon: _iconFor(uri)),
              title: link.label.isEmpty ? _where(uri) : link.label,
              subtitle: link.label.isEmpty ? null : _where(uri),
              trailing: Icon(
                CupertinoIcons.arrow_up_right,
                size: 17,
                color: palette.muted,
              ),
              // With nothing to open it, the address itself is copied.
              onTap: () => openBigEventLink(
                context,
                ref,
                uri,
                copyText: uri.hasAuthority ? link.url : uri.path,
                copiedMessage: switch (uri.scheme) {
                  'mailto' => l10n.bigEventCopiedEmail,
                  'tel' => l10n.bigEventCopiedPhone,
                  _ => l10n.bigEventCopiedLink,
                },
              ),
            ),
        ],
      ),
    );
  }

  /// The site, the email address or the phone number a link goes to.
  static String _where(Uri uri) => uri.hasAuthority ? uri.host : uri.path;

  static IconData _iconFor(Uri uri) {
    if (uri.isScheme('mailto')) return CupertinoIcons.mail;
    if (uri.isScheme('tel')) return CupertinoIcons.phone;
    return CupertinoIcons.link;
  }
}
