import 'package:flutter/material.dart';

import '../../../core/utils/navigation_utils.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../widgets/biso/biso.dart';
import 'bus_checkin_route.dart';

/// The chosen bus's list on the chosen leg. A placeholder until Task 4 of
/// Stage 6b fills it (ruling R1).
class BusListScreen extends StatelessWidget {
  const BusListScreen({super.key});

  @override
  Widget build(BuildContext context) => BisoPage(
    title: AppLocalizations.of(context)!.busCheckinTitle,
    largeTitle: false,
    leading: BisoBackButton(
      onPressed: () => NavigationUtils.safeGoBack(
        context,
        fallbackRoute: busCheckinScanPath,
      ),
    ),
    body: const SizedBox.shrink(),
  );
}
