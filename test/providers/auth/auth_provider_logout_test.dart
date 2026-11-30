import 'dart:async';
import 'dart:io';

import 'package:appwrite/appwrite.dart';
import 'package:biso/data/models/user_model.dart';
import 'package:biso/data/services/auth_service.dart';
import 'package:biso/data/services/device_subscription_store.dart';
import 'package:biso/data/services/notification_service.dart';
import 'package:biso/providers/auth/auth_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:biso/providers/provider_retry.dart';

import 'package:shared_preferences/shared_preferences.dart';

/// [notifier], built in a container of its own, as the app's provider builds
/// it.
AuthNotifier _built(AuthNotifier notifier) {
  final container = ProviderContainer(
    retry: noAutomaticRetry,
    overrides: [authStateProvider.overrideWith(() => notifier)],
  );
  addTearDown(container.dispose);
  return container.read(authStateProvider.notifier);
}

/// Resolves the session to "nobody signed in" without a network call, and
/// records sign-outs instead of deleting a session - ending [session], when
/// given, as deleting it would.
class _FakeAuthService extends AuthService {
  _FakeAuthService({this.session, this.log, this.signedIn});

  final _SessionAccount? session;
  int logoutCalls = 0;
  int clearSessionCalls = 0;

  /// Records each session deletion, in order with whatever else logs here.
  final List<String>? log;

  /// Who is signed in, restored as on an offline launch; nobody when null.
  final UserModel? signedIn;

  @override
  Future<UserModel?> getCurrentUser() async {
    if (signedIn != null) throw NetworkException('offline');
    return null;
  }

  @override
  Future<UserModel?> getCachedSessionUser() async => signedIn;

  @override
  Future<void> logout() async {
    logoutCalls++;
    session?.valid = false;
  }

  @override
  Future<void> clearSession() async {
    clearSessionCalls++;
    log?.add('clearSession');
    session?.valid = false;
  }
}

/// An [Account] whose session sign-out ends, and which deletes push targets
/// only while that session lasts.
class _SessionAccount extends Account {
  _SessionAccount() : super(Client());

  bool valid = true;

  /// Every push target deleted, in order.
  final List<String> deletedTargets = <String>[];

  @override
  Future deletePushTarget({required String targetId}) async {
    if (!valid) throw AppwriteException('no session', 401);
    deletedTargets.add(targetId);
  }
}

/// A [NotificationService] whose Firebase calls can be made to never answer.
class _StuckService extends NotificationService {
  _StuckService({
    this.reconcileHangs = false,
    this.tokenDeletionHangs = false,
    Account? account,
  }) : super.withAccount(account ?? Account(Client()));

  /// Whether a reconcile never gets past its permission check.
  final bool reconcileHangs;

  /// Whether deleting the FCM token never answers.
  final bool tokenDeletionHangs;

  final Completer<void> _never = Completer<void>();

  @override
  Future<bool> checkPlatformPermission() async {
    if (reconcileHangs) await _never.future;
    return true;
  }

  @override
  Future<void> deletePlatformToken() async {
    if (tokenDeletionHangs) await _never.future;
  }
}

class _ThrowingCleanupService extends NotificationService {
  _ThrowingCleanupService() : super.withAccount(Account(Client()));

  @override
  Future<void> clearToken() async => throw StateError('cleanup exploded');
}

/// Records the notification cleanup in [log], and does nothing else.
class _LoggingCleanupService extends NotificationService {
  _LoggingCleanupService(this.log) : super.withAccount(Account(Client()));

  final List<String> log;

  @override
  Future<void> clearToken() async => log.add('clearToken');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // Constructing an Appwrite Client asks path_provider for a cookie
    // directory, which has no implementation under `flutter test`.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });

  tearDownAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
  });

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('AuthNotifier.logout', () {
    testWidgets(
      'signs the student out at kSignOutCleanupTimeout when the notification '
      'cleanup hangs, leaving the pending token invalidation recorded so the '
      'next launch retries it: once sign-out joined the queue, a hung cleanup '
      'would otherwise have hung sign-out forever',
      (tester) async {
        final authService = _FakeAuthService();
        final notifier = _built(
          AuthNotifier(
            authService: authService,
            notificationService: _StuckService(tokenDeletionHangs: true),
          ),
        );
        await tester.pump();

        var signedOut = false;
        unawaited(notifier.logout().then((_) => signedOut = true));

        await tester.pump(kSignOutCleanupTimeout - const Duration(seconds: 1));
        expect(signedOut, isFalse, reason: 'cleanup still has time left');

        await tester.pump(const Duration(seconds: 1));
        expect(signedOut, isTrue);
        expect(authService.logoutCalls, 1);
        expect(notifier.state.isAuthenticated, isFalse);
        expect(notifier.state.isLoading, isFalse);
        expect(
          await DeviceSubscriptionStore().readPendingTokenInvalidation(),
          isTrue,
        );

        // The cleanup is abandoned at its own bound, and stays recorded.
        await tester.pump(kNotificationRunTimeout);
        expect(
          await DeviceSubscriptionStore().readPendingTokenInvalidation(),
          isTrue,
        );
      },
    );

    testWidgets(
      'does not leave the cleanup queued behind a hung reconcile: the '
      'reconcile is abandoned, and the push target is deleted while the '
      'session it needs is still valid. Queued, the cleanup waited up to '
      'kNotificationRunTimeout, sign-out deleted the session at '
      'kSignOutCleanupTimeout, and the target could then no longer be deleted',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'push_target_id': 'target-1',
        });
        final account = _SessionAccount();
        final authService = _FakeAuthService(session: account);
        final service = _StuckService(reconcileHangs: true, account: account);
        final notifier = _built(
          AuthNotifier(
            authService: authService,
            notificationService: service,
          ),
        );
        await tester.pump();

        ReconcileOutcome? outcome;
        unawaited(
          service
              .reconcile(campusId: '1', locale: 'en')
              .then((o) => outcome = o),
        );
        await tester.pump();
        expect(outcome, isNull, reason: 'the reconcile hangs');

        var signedOut = false;
        unawaited(notifier.logout().then((_) => signedOut = true));
        await tester.pump(); // no time passes

        expect(outcome, ReconcileOutcome.unavailable);
        expect(signedOut, isTrue, reason: 'nothing was waited for');
        expect(account.deletedTargets, ['target-1']);
        expect(account.valid, isFalse, reason: 'and only then signed out');
        expect(authService.logoutCalls, 1);
        final store = DeviceSubscriptionStore();
        expect(await store.readTargetId(), isNull);
        expect(await store.readPendingTokenInvalidation(), isFalse);
      },
    );

    test(
      'still deletes the session when the notification cleanup throws: a '
      'cleanup failure must never leave a student unable to sign out',
      () async {
        final authService = _FakeAuthService();
        final notifier = _built(
          AuthNotifier(
            authService: authService,
            notificationService: _ThrowingCleanupService(),
          ),
        );
        await pumpEventQueue();

        await notifier.logout();

        expect(authService.logoutCalls, 1);
        expect(notifier.state.isAuthenticated, isFalse);
        expect(notifier.state.error, isNull);
      },
    );
  });

  group('AuthNotifier.clearSession', () {
    test('detaches this device from push notifications before deleting the '
        'session, as sign-out does: deleting it alone left the previous '
        "account's push target and live token on the device, so it went on "
        "receiving that account's pushes and the next student's registration "
        'was refused with a 409 no target of theirs matched', () async {
      final log = <String>[];
      final authService = _FakeAuthService(log: log);
      final notifier = _built(
        AuthNotifier(
          authService: authService,
          notificationService: _LoggingCleanupService(log),
        ),
      );
      await pumpEventQueue();

      await notifier.clearSession();

      expect(log, ['clearToken', 'clearSession']);
      expect(notifier.state.isAuthenticated, isFalse);
      expect(notifier.state.isLoading, isFalse);
    });

    testWidgets(
      'deletes the session at kSignOutCleanupTimeout when the notification '
      'cleanup hangs, leaving the pending token invalidation recorded',
      (tester) async {
        final authService = _FakeAuthService();
        final notifier = _built(
          AuthNotifier(
            authService: authService,
            notificationService: _StuckService(tokenDeletionHangs: true),
          ),
        );
        await tester.pump();

        var cleared = false;
        unawaited(notifier.clearSession().then((_) => cleared = true));

        await tester.pump(kSignOutCleanupTimeout - const Duration(seconds: 1));
        expect(cleared, isFalse, reason: 'cleanup still has time left');

        await tester.pump(const Duration(seconds: 1));
        expect(cleared, isTrue);
        expect(authService.clearSessionCalls, 1);
        expect(
          await DeviceSubscriptionStore().readPendingTokenInvalidation(),
          isTrue,
        );

        // Let the abandoned cleanup reach its own bound.
        await tester.pump(kNotificationRunTimeout);
      },
    );

    test(
      'still deletes the session when the notification cleanup throws',
      () async {
        final authService = _FakeAuthService();
        final notifier = _built(
          AuthNotifier(
            authService: authService,
            notificationService: _ThrowingCleanupService(),
          ),
        );
        await pumpEventQueue();

        await notifier.clearSession();

        expect(authService.clearSessionCalls, 1);
        expect(notifier.state.isAuthenticated, isFalse);
        expect(notifier.state.error, isNull);
      },
    );
  });

  group("an account's big events", () {
    const student = UserModel(id: 'u1', name: 'Kari', email: 'k@example.com');
    const left = <String, Object>{
      'big_event_view_u2_wg-2027_no': '{}',
      'big_event_checklist_u2_wg-2027': <String>['c1'],
      'language': 'no',
    };

    setUp(
      () => SharedPreferences.setMockInitialValues(<String, Object>{
        ...left,
        'big_event_view_u1_wg-2027_no': '{}',
        'big_event_view_u1_wg-2027_en': '{}',
        'big_event_list_u1': '{}',
        'big_event_checklist_u1_wg-2027': <String>['c1'],
      }),
    );

    Future<AuthNotifier> signedIn() async {
      final notifier = _built(
        AuthNotifier(
          authService: _FakeAuthService(signedIn: student),
          notificationService: _LoggingCleanupService(<String>[]),
        ),
      );
      await pumpEventQueue();
      expect(notifier.state.signedInUserId, 'u1');
      return notifier;
    }

    test('go from the device on sign-out: roommates and contact phones '
        'must not stay for the next person', () async {
      await (await signedIn()).logout();
      expect(
        (await SharedPreferences.getInstance()).getKeys(),
        left.keys.toSet(),
      );
    });

    test('go when every session is cleared, too', () async {
      await (await signedIn()).clearSession();
      expect(
        (await SharedPreferences.getInstance()).getKeys(),
        left.keys.toSet(),
      );
    });
  });
}
