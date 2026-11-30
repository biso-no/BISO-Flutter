import 'package:flutter/material.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../widgets/biso/biso.dart';
import 'bus_checkin_route.dart';

/// Scans member passes at the door of the chosen bus. A placeholder until
/// Task 3 of Stage 6b fills it.
class BusCheckinScannerScreen extends StatelessWidget {
  const BusCheckinScannerScreen({super.key});

  @override
  Widget build(BuildContext context) => BisoPage(
    title: AppLocalizations.of(context)!.busCheckinTitle,
    largeTitle: false,
    leading: BisoBackButton(
      onPressed: () =>
          NavigationUtils.safeGoBack(context, fallbackRoute: busCheckinPath),
    ),
    body: const SizedBox.shrink(),
  );
}
