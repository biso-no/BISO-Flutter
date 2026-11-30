import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/big_event_view.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/big_events/big_event_screen_providers.dart';
import '../biso/biso.dart';
import 'format.dart';

/// Opens [uri] outside the app: a call, an email, a map or a web page.
///
/// When nothing can (no mail app, the iOS Simulator), [copyText] is copied
/// and [copiedMessage] says so, so the tap is never a dead end. As
/// `campus_leadership_section.dart` does, through
/// [bigEventLinkOpenerProvider] so tests can see what opens.
Future<void> openBigEventLink(
  BuildContext context,
  WidgetRef ref,
  Uri uri, {
  required String copyText,
  required String copiedMessage,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final open = ref.read(bigEventLinkOpenerProvider);
  var opened = false;
  try {
    opened = await open(uri);
  } on Object {
    opened = false;
  }
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: copyText));
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(copiedMessage)));
}

/// The organizers' links (feedback form, ski rental…), each opened in the
/// browser.
class BigEventLinksSection extends ConsumerWidget {
  const BigEventLinksSection({super.key, required this.links});

  final List<BigEventLink> links;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = BisoPalette.of(context);
    final shown = [
      for (final link in links)
        if (bigEventWebUri(link.url) case final uri?) (link: link, uri: uri),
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
              leading: const BisoIconTile(icon: CupertinoIcons.link),
              title: link.label.isEmpty ? uri.host : link.label,
              subtitle: link.label.isEmpty ? null : uri.host,
              trailing: Icon(
                CupertinoIcons.arrow_up_right,
                size: 17,
                color: palette.muted,
              ),
              onTap: () => openBigEventLink(
                context,
                ref,
                uri,
                copyText: link.url,
                copiedMessage: l10n.bigEventCopiedLink,
              ),
            ),
        ],
      ),
    );
  }
}
