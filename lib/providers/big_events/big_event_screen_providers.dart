import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_provider.dart';

/// Opens a phone number, an email address, a map or a web page outside the
/// app. A provider so tests can see what opens.
final bigEventLinkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Whether the session is still being restored: nobody is signed in yet, but
/// someone may be. The trip screen waits rather than asking to sign in, since
/// a push tap can cold-start the app straight onto it.
///
/// As `membershipUserIdProvider` reads it: `isLoading` alone is also set for
/// actions on an account that is already signed in.
final bigEventSessionPendingProvider = Provider<bool>(
  (ref) => ref.watch(
    authStateProvider.select((state) => state.isLoading && state.user == null),
  ),
);
