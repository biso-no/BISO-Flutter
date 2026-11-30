import 'package:biso/core/theme/premium_theme.dart';
import 'package:biso/data/models/app_config.dart';
import 'package:biso/data/models/campus_model.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/bus_checkin/bus_checkin_route.dart';
import 'package:biso/presentation/screens/explore/explore_screen.dart';
import 'package:biso/presentation/widgets/biso/biso.dart';
import 'package:biso/providers/benefits/benefits_providers.dart';
import 'package:biso/providers/bus_checkin/bus_checkin_providers.dart';
import 'package:biso/providers/campus/campus_data_provider.dart';
import 'package:biso/providers/campus/campus_provider.dart';
import 'package:biso/providers/config/app_config_provider.dart';
import 'package:biso/providers/large_event/large_event_provider.dart';
import 'package:biso/providers/member_pass/scanner_access_provider.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/fake_bus_checkin_api.dart';
import '../../../helpers/fake_member_pass_api.dart';

const _campus = CampusModel(
  id: 'oslo',
  name: 'Oslo',
  description: 'Test campus',
  location: 'Oslo',
  imageUrl: '',
  heroImageUrl: '',
  stats: CampusStats(),
);

class _Locale extends LocaleNotifier {}

void main() {
  late FixedBusCheckinAccess access;

  Future<void> pump(
    WidgetTester tester,
    BusCheckinAccessState? state, {
    ScannerAccessState scanner = const ScannerDenied(),
  }) async {
    access = FixedBusCheckinAccess(state);
    final router = GoRouter(
      initialLocation: '/explore',
      routes: [
        GoRoute(path: '/explore', builder: (_, _) => const ExploreScreen()),
        GoRoute(
          path: busCheckinPath,
          builder: (_, _) => const Scaffold(body: Text('Bus check-in gate')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: [
          filterCampusProvider.overrideWithValue(_campus),
          campusInitializedProvider.overrideWithValue(true),
          currentCampusDataProvider.overrideWithValue(
            const AsyncValue.data(null),
          ),
          appConfigProvider.overrideWith((ref) async => const AppConfig()),
          featuredLargeEventProvider.overrideWithValue(null),
          localeProvider.overrideWith(() => _Locale()),
          scannerAccessProvider.overrideWith(() => FixedScannerAccess(scanner)),
          busCheckinAccessProvider.overrideWith(() => access),
          campusBenefitsProvider('oslo').overrideWith((_) async => const []),
        ],
        child: MaterialApp.router(
          theme: PremiumTheme.build(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('the explore tile shows only with access', (tester) async {
    await pump(tester, grantedWinterGames);
    expect(find.text('Bus check-in'), findsOneWidget);
    expect(find.text('Scan member passes at the bus door'), findsOneWidget);

    for (final state in <BusCheckinAccessState?>[
      const BusCheckinDenied(),
      const BusCheckinSignedOut(),
      const BusCheckinNotConfigured(),
      const BusCheckinCheckFailed(),
      const BusCheckinGranted([]),
      null,
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(tester, state);
      expect(find.text('Bus check-in'), findsNothing, reason: '$state');
    }
  });

  testWidgets('it comes right after the scanner tile', (tester) async {
    await pump(tester, grantedWinterGames, scanner: grantedAccess);
    final titles = tester
        .widgetList<BisoListRow>(find.byType(BisoListRow))
        .map((row) => row.title)
        .toList();
    expect(titles.take(3), [
      'Member benefits',
      'Scan memberships',
      'Bus check-in',
    ]);
  });

  testWidgets('the tile opens bus check-in', (tester) async {
    await pump(tester, grantedWinterGames);
    await tester.tap(find.text('Bus check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Bus check-in gate'), findsOneWidget);
  });

  testWidgets('opening Explore asks whether check-in access is still fresh', (
    tester,
  ) async {
    await pump(tester, const BusCheckinDenied());
    expect(access.forcedCalls, [false]);
  });
}
