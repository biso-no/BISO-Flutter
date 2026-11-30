import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:biso/providers/provider_retry.dart';

import 'firebase_options.dart';
import 'core/theme/biso_navigation.dart';
import 'core/theme/premium_theme.dart';
import 'core/logging/logging_config.dart';
// Appwrite services are now globally initialized
import 'generated/l10n/app_localizations.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/magic_link_verify_screen.dart';
import 'presentation/screens/auth/otp_verification_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/home/premium_home_screen.dart';
import 'presentation/screens/explore/explore_screen.dart';
import 'presentation/screens/explore/events_screen.dart';
// marketplace screen imported as alias below
import 'presentation/screens/explore/marketplace_screen.dart' as market;
import 'presentation/screens/explore/sell_product_screen.dart';
import 'presentation/screens/explore/product_detail_screen.dart';
import 'presentation/screens/explore/webshop_product_detail_screen.dart';
import 'presentation/screens/shop/cart_screen.dart';
import 'presentation/screens/shop/checkout_screen.dart';
import 'presentation/screens/shop/order_screen.dart';
import 'presentation/screens/shop/orders_screen.dart';
import 'data/models/webshop_product_model.dart';
import 'presentation/screens/explore/jobs_screen.dart';
import 'presentation/screens/jobs/job_application_screen.dart';
import 'presentation/screens/jobs/job_detail_screen.dart';
import 'presentation/screens/jobs/my_applications_screen.dart';
import 'data/models/job_model.dart';
import 'presentation/screens/explore/expenses_screen.dart';
import 'presentation/screens/expense/create_expense_screen.dart';
import 'presentation/screens/explore/units_overview_screen.dart';
import 'presentation/screens/explore/unit_detail_screen.dart';
import 'presentation/screens/explore/departures_screen.dart';
import 'presentation/screens/explore/campus_detail_screen.dart';
import 'presentation/screens/ai_chat/ai_chat_screen.dart';
import 'presentation/screens/benefits/benefit_detail_screen.dart';
import 'presentation/screens/benefits/benefits_screen.dart';
import 'presentation/screens/profile/membership_screen.dart';
import 'presentation/screens/profile/member_pass_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/notifications/notifications_screen.dart';
import 'presentation/screens/notifications/announcement_detail_screen.dart';
import 'presentation/widgets/notification_topics_prompt.dart';
import 'presentation/widgets/update_recommended_dialog.dart';
import 'presentation/widgets/update_required_overlay.dart';
import 'providers/auth/auth_provider.dart';
import 'providers/ui/locale_provider.dart';
import 'providers/ui/theme_mode_provider.dart';
import 'presentation/screens/big_events/big_event_info_screen.dart';
import 'presentation/screens/big_events/big_event_programme_screen.dart';
import 'presentation/screens/big_events/big_event_screen.dart';
import 'presentation/screens/big_events/big_event_updates_screen.dart';
import 'presentation/screens/events/event_detail_screen.dart';
import 'presentation/screens/news/news_detail_screen.dart';
import 'presentation/screens/news/news_list_screen.dart';
import 'presentation/screens/events/large_event_screen.dart';
import 'presentation/screens/scanner/scanner_route.dart';
import 'presentation/screens/bus_checkin/bus_checkin_route.dart';
import 'data/models/large_event_model.dart';
import 'data/models/update_decision.dart';
import 'data/services/large_event_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/deep_link_service.dart';
import 'data/services/expense_intake_service.dart';
import 'providers/campus/campus_provider.dart';
import 'providers/config/update_prompt_provider.dart';
import 'providers/membership/membership_checkout_provider.dart';
import 'providers/membership/membership_overview_provider.dart';
import 'providers/notification/notification_provider.dart';
import 'providers/notification/push_language_sync_provider.dart';
import 'providers/shop/checkout_provider.dart';

// Background message handler for Firebase
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Handle background messages here if needed
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize logging system early
  await LoggingConfig.initialize();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Firebase Messaging for background notifications
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notification service
  await NotificationService().initialize();

  // Initialize deep link service (with error handling)
  try {
    await DeepLinkService().initialize();
  } catch (e) {
    debugPrint('Warning: Deep link service failed to initialize: $e');
    // Continue app startup even if deep links fail
  }

  await ExpenseIntakeService.instance.initialize();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const ProviderScope(retry: noAutomaticRetry, child: BisoApp()));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    DeepLinkService().flushPendingLinks();
    ExpenseIntakeService.instance.handlePendingNativeEntrypoints();
  });
}

class BisoApp extends ConsumerWidget {
  const BisoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch auth state and initialize user data when authenticated
    ref.watch(authStateProvider);
    // Ensure campus is initialized before rendering content on first launch
    final _ = ref.watch(campusInitializedProvider);
    // Start feature flag resolution at launch so shop routes do not decide
    // their initial mode from a screen-local loading state.
    ref.watch(market.marketplaceFeatureEnabledProvider);
    // Build the checkout controller at launch rather than on first visit to a
    // shop screen. It is what restores and resolves a payment completed while
    // the app was evicted, and a cold launch to Home would otherwise never
    // construct it — leaving a paid order's cart uncleared. Watching the
    // notifier (never the state) keeps every checkout transition from
    // rebuilding the whole app.
    //
    // Not until the session has been resolved, though. Recovery mutates the
    // cart, and the cart is per-account: built while `authState` is still
    // loading it would be built for nobody, discard the signed-in buyer's
    // persisted lines as someone else's, and then persist that emptiness.
    // Every exit from `_checkAuthState` clears `isLoading`, so this always
    // arrives — the rebuild that follows constructs the controller.
    if (!ref.watch(authStateProvider.select((state) => state.isLoading))) {
      ref.watch(checkoutControllerProvider.notifier);
      // Verify the student's membership at launch, whether or not a
      // membership screen is ever opened. Listening (not watching) keeps the
      // overview alive without rebuilding the app on every check.
      ref.listen(membershipOverviewProvider, (_, _) {});
      // Like the shop's checkout controller: built at launch so a membership
      // paid while the app was evicted is resolved without visiting a screen.
      ref.watch(membershipCheckoutControllerProvider.notifier);
    }

    // Ask for the config again when the app comes back after an hour or more
    // (on every return while blocked), so a student who never closes the app
    // still hears of a new minimum version, and when the network comes back
    // after an offline launch. Watched from launch, which is when its clock
    // starts.
    ref.watch(appConfigResumeRefreshProvider);
    // Whether to block the app or nudge an update. The block is drawn by
    // `UpdateRequiredOverlay` below; watching it here too rebuilds the app
    // when a fresh answer arrives, so the nudge below is tried again then.
    final updatePrompt = ref.watch(updatePromptProvider);

    // Ask a signed-in student which topics they want, once. Gated the same way
    // as the checkout controller: not until the session has resolved, and only
    // once a profile exists so it never lands on top of onboarding. Never
    // under the update block either, where it could not be seen.
    final promptEligible =
        ref.watch(
          authStateProvider.select(
            (state) =>
                !state.isLoading &&
                state.isAuthenticated &&
                !state.needsOnboarding,
          ),
        ) &&
        updatePrompt != UpdatePrompt.required;
    final updateRecommended = updatePrompt == UpdatePrompt.recommended;
    if (promptEligible || updateRecommended) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = navigatorKey.currentContext;
        if (context == null) return;
        if (promptEligible) maybeShowTopicsPrompt(context, ref);
        // After the topics prompt, so the popup waits for one that has just
        // started deciding whether to show. Signed in or not.
        if (updateRecommended) maybeShowUpdateRecommended(context, ref);
      });
    }

    // Reconcile this device's subscriptions at launch, and again whenever the
    // student or their campus changes. Nothing else covers a returning user.
    ref.watch(topicReconcileProvider);
    // Tell the server which language to push in.
    ref.watch(pushLanguageSyncProvider);
    // And whenever the app comes back with notifications newly allowed in
    // the system settings, which none of the above notices.
    ref.watch(notificationPermissionResumeProvider);

    // Watch locale changes to update the app language
    final currentLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Auth state listener is now handled internally by AuthProvider
    // No need for external orchestration

    return MaterialApp.router(
      title: 'BISO',
      debugShowCheckedModeBanner: false,
      theme: PremiumTheme.lightTheme,
      darkTheme: PremiumTheme.darkTheme,
      themeMode: themeMode,
      locale: currentLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('no')],
      routerConfig: _router,
      // Above the Navigator, so the block covers every route.
      builder: (context, child) =>
          UpdateRequiredOverlay(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// The sub-routes of `/explore/products`.
///
/// Extracted so the ordering rule below can be tested: it is invisible at the
/// call site and breaks the whole cart flow when violated.
@visibleForTesting
List<RouteBase> productRoutes() {
  return [
    GoRoute(
      path: '/new',
      name: 'product-new',
      builder: (context, state) => const SellProductScreen(),
    ),
    // Every static single-segment route below MUST stay above
    // `/:productId`: go_router takes the first matching sibling,
    // so a wildcard placed first swallows `/cart`, `/checkout`
    // and `/orders` and renders a product detail screen for a
    // product called "cart".
    GoRoute(
      path: '/cart',
      name: 'shop-cart',
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: '/checkout',
      name: 'shop-checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
    // The buyer is sent here before leaving for the payment
    // provider, and the return deep link lands here too — so
    // there is always somewhere to come back to, whether they
    // finish, cancel, or just switch away mid-payment.
    GoRoute(
      path: '/order/:orderId',
      name: 'shop-order',
      builder: (context, state) => OrderScreen(
        orderId: state.pathParameters['orderId']!,
        initialStatus: state.uri.queryParameters['status'],
      ),
    ),
    GoRoute(
      path: '/orders',
      name: 'shop-orders',
      builder: (context, state) => const OrdersScreen(),
    ),
    GoRoute(
      path: '/:productId',
      name: 'product-detail',
      builder: (context, state) =>
          ProductDetailScreen(productId: state.pathParameters['productId']!),
    ),
    GoRoute(
      path: '/webshop/:productId',
      name: 'webshop-product-detail',
      builder: (context, state) {
        final product = state.extra as WebshopProduct?;
        // Callers that only have the id (e.g. showcase CTA deep
        // links) omit `extra`; the screen fetches the product
        // itself in that case.
        return WebshopProductDetailScreen(
          product: product,
          productId: state.pathParameters['productId'],
        );
      },
    ),
  ];
}

// Create router as a static instance to prevent rebuilding
final _router = GoRouter(
  navigatorKey: navigatorKey,
  initialLocation: '/',
  routes: [
    // Auth routes (outside shell)
    GoRoute(
      path: '/auth/login',
      name: 'login',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final useFallback = extra?['useFallback'] == true;
        return LoginScreen(useFallback: useFallback);
      },
    ),
    GoRoute(
      path: '/auth/verify-otp',
      name: 'verify-otp',
      builder: (context, state) =>
          OtpVerificationScreen(email: state.extra as String? ?? ''),
    ),
    GoRoute(
      path: '/auth/verify-magic-link',
      name: 'verify-magic-link',
      builder: (context, state) {
        final params = state.uri.queryParameters;
        return MagicLinkVerifyScreen(
          userId: params['userId'] ?? '',
          secret: params['secret'] ?? '',
        );
      },
    ),
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),

    membershipScannerRoute(),
    busCheckinRoute(),

    // Main app shell with tab navigation
    ShellRoute(
      builder: (context, state, child) {
        return _AppShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/big-events/:slug',
          name: 'big-event',
          builder: (context, state) =>
              BigEventScreen(slug: state.pathParameters['slug']!),
          routes: [
            GoRoute(
              path: 'programme',
              builder: (context, state) =>
                  BigEventProgrammeScreen(slug: state.pathParameters['slug']!),
            ),
            GoRoute(
              path: 'updates',
              builder: (context, state) =>
                  BigEventUpdatesScreen(slug: state.pathParameters['slug']!),
            ),
            GoRoute(
              path: 'info/:infoId',
              builder: (context, state) => BigEventInfoScreen(
                slug: state.pathParameters['slug']!,
                infoId: state.pathParameters['infoId']!,
              ),
            ),
          ],
        ),

        // Main tabs
        GoRoute(path: '/', redirect: (context, state) => '/home'),
        GoRoute(
          path: '/home',
          name: 'home',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: _HomePage()),
        ),
        GoRoute(
          path: '/explore',
          name: 'explore',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: _ExplorePage()),
          routes: [
            // Explore sub-routes - these will now properly return to explore tab
            GoRoute(
              path: '/events',
              name: 'events',
              builder: (context, state) => const EventsScreen(),
              routes: [
                GoRoute(
                  path: '/:eventId',
                  name: 'event-detail',
                  builder: (context, state) => EventDetailScreen(
                    idOrSlug: state.pathParameters['eventId']!,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: '/news',
              name: 'news',
              builder: (context, state) => const NewsListScreen(),
              routes: [
                GoRoute(
                  path: '/:newsId',
                  name: 'news-detail',
                  builder: (context, state) => NewsDetailScreen(
                    idOrSlug: state.pathParameters['newsId']!,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: '/departures',
              name: 'departures',
              builder: (context, state) => const DeparturesScreen(),
            ),
            GoRoute(
              path: '/products',
              name: 'products',
              builder: (context, state) => const market.MarketplaceScreen(),
              routes: [...productRoutes()],
            ),
            GoRoute(
              path: '/units',
              name: 'units',
              builder: (context, state) => const UnitsOverviewScreen(),
              routes: [
                GoRoute(
                  path: '/:id',
                  name: 'unit-detail',
                  builder: (context, state) {
                    final extra = state.extra as Map<String, dynamic>?;
                    final id = state.pathParameters['id']!;
                    final name = extra?['name'] as String? ?? 'Organization';
                    return UnitDetailScreen(
                      departmentId: id,
                      departmentName: name,
                    );
                  },
                ),
              ],
            ),
            GoRoute(
              path: '/expenses',
              name: 'expenses',
              builder: (context, state) => const ExpensesScreen(),
              routes: [
                GoRoute(
                  path: '/new',
                  name: 'expense-new',
                  builder: (context, state) => CreateExpenseScreen(
                    intakeBatchId: state.uri.queryParameters['batch'],
                    intakeError: state.uri.queryParameters['intakeError'],
                    intakeErrorId: state.uri.queryParameters['intakeErrorId'],
                  ),
                ),
              ],
            ),
            GoRoute(
              path: '/volunteer',
              name: 'volunteer',
              builder: (context, state) => const JobsScreen(),
              routes: [
                GoRoute(
                  path: '/:jobId',
                  name: 'job-detail',
                  builder: (context, state) =>
                      JobDetailScreen(idOrSlug: state.pathParameters['jobId']!),
                  routes: [
                    GoRoute(
                      path: '/apply',
                      name: 'job-apply',
                      builder: (context, state) {
                        final extra = state.extra;
                        return JobApplicationScreen(
                          jobId: state.pathParameters['jobId']!,
                          job: extra is JobModel ? extra : null,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            GoRoute(
              path: '/benefits',
              name: 'benefits',
              builder: (context, state) => BenefitsScreen(
                campusParam: state.uri.queryParameters['campus'],
              ),
              routes: [benefitDetailRoute()],
            ),
            GoRoute(
              path: '/ai-chat',
              name: 'ai-chat',
              builder: (context, state) => const AiChatScreen(),
            ),
            GoRoute(
              path: '/campus/:campusId',
              name: 'campus-detail',
              builder: (context, state) {
                final campusId = state.pathParameters['campusId']!;
                return CampusDetailScreen(campusId: campusId);
              },
            ),
          ],
        ),
        // Chat route temporarily removed from main tabs during launch
        GoRoute(
          path: '/profile',
          name: 'profile',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: _ProfilePage()),
          routes: [
            GoRoute(
              path: '/membership',
              name: 'membership',
              builder: (context, state) {
                final query = state.uri.queryParameters;
                return MembershipScreen(
                  returnedOrderId: query['orderId'],
                  returnedCancelled: query['cancelled'] == '1',
                );
              },
            ),
            GoRoute(
              path: '/member-pass',
              name: 'member-pass',
              builder: (context, state) => const MemberPassScreen(),
            ),
            GoRoute(
              path: '/applications',
              name: 'my-applications',
              builder: (context, state) => const MyApplicationsScreen(),
            ),
          ],
        ),
        ...inboxRoutes(),
      ],
    ),

    // Special routes (outside shell)
    GoRoute(
      path: '/events/large/:slug',
      name: 'large-event',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is LargeEventModel) {
          return LargeEventScreen(event: extra);
        }
        // Deep link fallback: fetch by slug
        final slug = state.pathParameters['slug'] ?? '';
        return _LargeEventLoader(slug: slug);
      },
    ),
  ],
);

/// The app's router, so tests can check where its routes sit.
@visibleForTesting
GoRouter get appRouter => _router;

/// The inbox and an announcement's detail.
///
/// They sit inside the tab shell, beside the tabs, so the event, article or
/// vacancy they open (also in the shell) is pushed above them and Back
/// returns to them. Outside the shell they could not push it: go_router
/// cannot stack a second copy of the shell, and the shell is already below
/// them when Home's bell opens the inbox.
@visibleForTesting
List<RouteBase> inboxRoutes() => [
  GoRoute(
    path: '/notifications',
    name: 'notifications',
    builder: (context, state) => const NotificationsScreen(),
  ),
  GoRoute(
    path: '/announcements/:id',
    name: 'announcement-detail',
    builder: (context, state) =>
        AnnouncementDetailScreen(announcementId: state.pathParameters['id']!),
  ),
];

// App Shell that contains the bottom navigation and manages tab state
class _AppShell extends ConsumerStatefulWidget {
  final Widget child;

  const _AppShell({required this.child});

  @override
  ConsumerState<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<_AppShell> {
  int _selectedIndex = 0;

  void _onTabChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // Navigate to the appropriate tab route
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/explore');
        break;
      case 2:
        context.go('/profile');
        break;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Update selected index based on current route
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) {
      _selectedIndex = 0;
    } else if (location.startsWith('/explore')) {
      _selectedIndex = 1;
    } else if (location.startsWith('/profile')) {
      _selectedIndex = 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BisoNavigationScaffold(
      routeKey: GoRouterState.of(context).uri.toString(),
      currentIndex: _selectedIndex,
      onSelected: _onTabChanged,
      destinations: [
        BisoNavDestination(
          icon: CupertinoIcons.house,
          activeIcon: CupertinoIcons.house_fill,
          label: l10n.homeMessage,
        ),
        BisoNavDestination(
          icon: CupertinoIcons.square_grid_2x2,
          activeIcon: CupertinoIcons.square_grid_2x2_fill,
          label: l10n.exploreMessage,
        ),
        BisoNavDestination(
          icon: CupertinoIcons.person_crop_circle,
          activeIcon: CupertinoIcons.person_crop_circle_fill,
          label: l10n.profileMessage,
        ),
      ],
      child: widget.child,
    );
  }
}

// Page wrapper components
class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return PremiumHomePage(
      navigateToTab: (int index) {
        switch (index) {
          case 1:
            context.go('/explore');
            break;
          case 2:
            context.go('/profile');
            break;
          default:
            context.go('/home');
            break;
        }
      },
    );
  }
}

class _ExplorePage extends StatelessWidget {
  const _ExplorePage();

  @override
  Widget build(BuildContext context) {
    return const ExploreScreen();
  }
}

// class _ChatPage removed during launch (chat disabled in bottom nav)

class _ProfilePage extends ConsumerWidget {
  const _ProfilePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    if (!authState.isAuthenticated && !authState.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/auth/login');
      });
      return const SizedBox.shrink();
    }

    return const ProfileScreen();
  }
}

class _LargeEventLoader extends StatefulWidget {
  final String slug;
  const _LargeEventLoader({required this.slug});
  @override
  State<_LargeEventLoader> createState() => _LargeEventLoaderState();
}

class _LargeEventLoaderState extends State<_LargeEventLoader> {
  LargeEventModel? _event;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final service = LargeEventService();
      final result = await service.fetchEventBySlug(widget.slug);
      if (!mounted) return;
      if (result != null) {
        setState(() {
          _event = result;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Event not found';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event')),
        body: Center(child: Text('Failed to load: $_error')),
      );
    }
    return LargeEventScreen(event: _event!);
  }
}
