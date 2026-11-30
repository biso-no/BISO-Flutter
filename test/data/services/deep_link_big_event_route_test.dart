import 'dart:async';

import 'package:biso/core/theme/premium_theme.dart';
import 'package:biso/data/services/deep_link_service.dart';
import 'package:biso/generated/l10n/app_localizations.dart';
import 'package:biso/presentation/screens/big_events/big_event_screen.dart';
import 'package:biso/presentation/screens/big_events/big_event_updates_screen.dart';
import 'package:biso/providers/big_events/big_events_providers.dart';
import 'package:biso/providers/provider_retry.dart';
import 'package:biso/providers/ui/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/big_events_fakes.dart';

/// The 5-minute refresh, which never fires here.
class _NoTimer implements Timer {
  @override
  bool get isActive => false;

  @override
  int get tick => 0;

  @override
  void cancel() {}
}

void main() {
  test('biso big-event link opens the trip', () {
    expect(
      routeForDeepLink(Uri.parse('biso://big-event?slug=winter-games-2027')),
      '/big-events/winter-games-2027',
    );
    expect(
      routeForDeepLink(Uri.parse('biso://big-event?id=winter-games-2027')),
      '/big-events/winter-games-2027',
    );
  });

  test('app universal link opens the trip', () {
    for (final url in [
      'https://biso.no/app/big-events/winter-games-2027',
      'https://www.biso.no/app/big-events/winter-games-2027',
      'https://biso.no/big-events/winter-games-2027',
    ]) {
      expect(routeForDeepLink(Uri.parse(url)), '/big-events/winter-games-2027');
    }
  });

  test('an empty slug goes home', () {
    expect(bigEventRouteFor(null), '/home');
    expect(bigEventRouteFor('  '), '/home');
    expect(routeForDeepLink(Uri.parse('biso://big-event')), '/home');
    expect(
      routeForDeepLink(Uri.parse('https://biso.no/app/big-events')),
      '/home',
    );
  });

  test('an odd slug is encoded', () {
    expect(bigEventRouteFor('a/b c'), '/big-events/a%2Fb%20c');
  });

  group('a link to a trip that is open', () {
    late FakeBigEventsApi api;

    /// The app at [location], showing the trip screen or one of its pages.
    Future<void> open(WidgetTester tester, String location) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      api = FakeBigEventsApi()..view = bigEventView('WG');
      final router = GoRouter(
        navigatorKey: navigatorKey,
        initialLocation: location,
        routes: [
          GoRoute(
            path: '/big-events/:slug',
            builder: (_, state) =>
                BigEventScreen(slug: state.pathParameters['slug']!),
            routes: [
              GoRoute(
                path: 'updates',
                builder: (_, state) =>
                    BigEventUpdatesScreen(slug: state.pathParameters['slug']!),
              ),
            ],
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          retry: noAutomaticRetry,
          overrides: [
            bigEventsApiProvider.overrideWithValue(api),
            bigEventsUserIdProvider.overrideWithValue('u1'),
            bigEventsClockProvider.overrideWithValue(() => bigEventsT0),
            bigEventsTimerProvider.overrideWithValue((_, _) => _NoTimer()),
            localeProvider.overrideWith(() => FakeLocale('en')),
          ],
          child: MaterialApp.router(
            theme: PremiumTheme.build(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('fetches it again: a push tapped on the trip shows what '
        'changed', (tester) async {
      await open(tester, '/big-events/$bigEventSlug');
      expect(api.viewCalls, 1);

      DeepLinkService().handleDeepLink(
        Uri.parse('biso://big-event?slug=$bigEventSlug'),
      );
      await tester.pumpAndSettle();
      expect(api.viewCalls, 2);
      expect(find.byType(BigEventScreen), findsOneWidget);
    });

    testWidgets('to one of its pages fetches it again too', (tester) async {
      await open(tester, '/big-events/$bigEventSlug/updates');
      expect(api.viewCalls, 1);

      DeepLinkService().queueRoute('/big-events/$bigEventSlug/updates');
      await tester.pumpAndSettle();
      expect(api.viewCalls, 2);
    });

    testWidgets('to another trip leaves this one alone', (tester) async {
      await open(tester, '/big-events/$bigEventSlug');

      DeepLinkService().handleDeepLink(Uri.parse('biso://big-event?slug=x'));
      await tester.pumpAndSettle();
      expect(api.viewSlugs, [bigEventSlug, 'x']);
    });
  });
}
