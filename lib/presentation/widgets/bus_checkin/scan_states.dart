import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../generated/l10n/app_localizations.dart';
import '../../../providers/bus_checkin/bus_checkin_controller.dart';
import '../biso/biso.dart';
import '../member_pass/pass_colors.dart';

/// While access and the chosen bus load, or while leaving.
class BusCheckinWaiting extends StatelessWidget {
  const BusCheckinWaiting({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: PassColors.scannerBackground,
    body: SafeArea(
      child: Stack(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose,
            icon: const Icon(CupertinoIcons.xmark, color: PassColors.cardInk),
          ),
          const Center(
            child: CupertinoActivityIndicator(
              radius: 18,
              color: PassColors.cardInk,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Check-in has ended here (B5): the scanner or the bus list can no longer
/// be worked, so only leaving is left.
class BusCheckinClosedPage extends StatelessWidget {
  const BusCheckinClosedPage({
    super.key,
    required this.reason,
    required this.onClose,
  });

  final BusCheckinCloseReason reason;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noAccess = reason == BusCheckinCloseReason.noAccess;
    return BisoPage(
      title: l10n.busCheckinTitle,
      largeTitle: false,
      leading: BisoBackButton(onPressed: onClose),
      body: Center(
        child: BisoEmptyState(
          icon: noAccess
              ? CupertinoIcons.lock
              : CupertinoIcons.exclamationmark_triangle,
          title: noAccess ? l10n.busCheckinAccessLost : l10n.busCheckinNotReady,
          action: FilledButton(
            onPressed: onClose,
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ),
      ),
    );
  }
}
