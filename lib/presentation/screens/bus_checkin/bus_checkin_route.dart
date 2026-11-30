import 'package:go_router/go_router.dart';

import 'bus_checkin_gate.dart';
import 'bus_checkin_scanner_screen.dart';
import 'bus_list_screen.dart';

const busCheckinPath = '/explore/bus-checkin';

/// The scanner for the chosen bus and leg (`busCheckinSelectionProvider`).
const busCheckinScanPath = '$busCheckinPath/scan';

/// The chosen bus's list on the chosen leg.
const busCheckinListPath = '$busCheckinPath/list';

/// Full screen, outside the tab shell, like `membershipScannerRoute()`. The
/// gate checks access on every arrival, including cold starts and deep
/// links. The bus and leg travel in `busCheckinChoiceProvider`, not in the
/// path.
GoRoute busCheckinRoute() => GoRoute(
  path: busCheckinPath,
  name: 'bus-checkin',
  builder: (context, state) => const BusCheckinGate(),
  routes: [
    GoRoute(
      path: 'scan',
      name: 'bus-checkin-scan',
      builder: (context, state) => const BusCheckinScannerScreen(),
    ),
    GoRoute(
      path: 'list',
      name: 'bus-checkin-list',
      builder: (context, state) => const BusListScreen(),
    ),
  ],
);
