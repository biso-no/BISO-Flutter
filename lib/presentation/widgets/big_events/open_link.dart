import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/big_events/big_event_screen_providers.dart';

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
