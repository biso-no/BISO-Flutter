import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_providers.dart';
import '../../widgets/biso/biso.dart';
import 'bus_checkin_choose_screen.dart';
import 'bus_checkin_route.dart';

/// Shows bus check-in only to helpers the server gives access to. A bus and
/// leg remembered from before, while still valid, go straight to the
/// scanner; otherwise the helper chooses them.
class BusCheckinGate extends ConsumerStatefulWidget {
  const BusCheckinGate({super.key});

  @override
  ConsumerState<BusCheckinGate> createState() => _BusCheckinGateState();
}

class _BusCheckinGateState extends ConsumerState<BusCheckinGate> {
  /// Whether going straight to the scanner is settled. Only an arrival on
  /// top goes there, once: coming back from the scanner shows the buses.
  bool _decided = false;

  /// The scanner is being opened over the gate.
  bool _forwarding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref.read(busCheckinAccessProvider.notifier).ensureFresh(force: true),
      );
    });
  }

  Future<void> _openScanner() async {
    await context.push<void>(busCheckinScanPath);
    if (mounted) setState(() => _forwarding = false);
  }

  /// Decides once, when access and the remembered choice are both known,
  /// whether to go straight to the scanner.
  void _decide(BusCheckinSelection? selection) {
    _decided = true;
    if (selection == null) return;
    _forwarding = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_openScanner());
    });
  }

  void _retry() => unawaited(
    ref.read(busCheckinAccessProvider.notifier).ensureFresh(force: true),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Built under the scanner, as after a link straight to it: the helper
    // is there already, and coming back must show the buses. (Off screen,
    // Riverpod pauses this gate, so it cannot tell until it is back on top.)
    if (!(ModalRoute.isCurrentOf(context) ?? true)) _decided = true;
    final async = ref.watch(busCheckinAccessProvider);
    final value = async.value;

    if (value is BusCheckinGranted && value.events.isNotEmpty) {
      final choice = ref.watch(busCheckinChoiceProvider);
      final selection = ref.watch(busCheckinSelectionProvider);
      if (choice.isLoading && !choice.hasValue) {
        return _page(l10n, const CupertinoActivityIndicator());
      }
      if (!_decided) _decide(selection);
      if (_forwarding) return _page(l10n, const CupertinoActivityIndicator());
      return BusCheckinChooseScreen(events: value.events);
    }

    if (value == null || async.isLoading) {
      return _page(l10n, const CupertinoActivityIndicator());
    }
    return _page(l10n, switch (value) {
      BusCheckinSignedOut() => BisoEmptyState(
        icon: CupertinoIcons.person_crop_circle,
        title: l10n.busCheckinSignedOut,
        action: FilledButton(
          onPressed: () => context.go('/auth/login'),
          child: Text(l10n.memberPassSignIn),
        ),
      ),
      // Check-in may be set up a minute later (R7): ask again.
      BusCheckinNotConfigured() => BisoEmptyState(
        icon: CupertinoIcons.exclamationmark_triangle,
        title: l10n.busCheckinNotReady,
        action: FilledButton(
          onPressed: _retry,
          child: Text(l10n.tryAgainMessage),
        ),
      ),
      BusCheckinCheckFailed() => BisoEmptyState(
        icon: CupertinoIcons.wifi_slash,
        title: l10n.busCheckinCheckFailed,
        action: FilledButton(
          onPressed: _retry,
          child: Text(l10n.tryAgainMessage),
        ),
      ),
      // Denied, or a grant without a single bus.
      BusCheckinDenied() || BusCheckinGranted() => BisoEmptyState(
        icon: CupertinoIcons.lock,
        title: l10n.busCheckinNoAccess,
      ),
    });
  }

  Widget _page(AppLocalizations l10n, Widget body) => BisoPage(
    title: l10n.busCheckinTitle,
    largeTitle: false,
    leading: BisoBackButton(
      onPressed: () =>
          NavigationUtils.safeGoBack(context, fallbackRoute: '/explore'),
    ),
    body: Center(child: body),
  );
}
