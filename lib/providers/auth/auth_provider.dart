import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import '../../data/services/api_auth.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/appwrite_service.dart';
import '../../data/services/big_event_cache.dart';
import '../../data/services/bi_sign_in_service.dart';
import '../../data/services/notification_service.dart';

import '../../core/logging/print_migration.dart';
import 'bi_sign_in_service_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;
  final String? pendingUserId; // Store userId from OTP send
  final bool hasProfile;
  final bool isProfileComplete;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
    this.pendingUserId,
    this.hasProfile = false,
    this.isProfileComplete = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
    String? pendingUserId,
    bool? hasProfile,
    bool? isProfileComplete,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      pendingUserId: pendingUserId ?? this.pendingUserId,
      hasProfile: hasProfile ?? this.hasProfile,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
    );
  }

  bool get needsOnboarding => isAuthenticated && !isProfileComplete;

  /// The signed-in user's id, or null when nobody is signed in.
  ///
  /// Not simply [user]'s id: [copyWith] cannot clear [user], so a state that
  /// is no longer authenticated can still carry the last user.
  String? get signedInUserId => isAuthenticated ? user?.id : null;
}

class AuthNotifier extends Notifier<AuthState> {
  /// The services default to the providers', or to a lazily built
  /// [NotificationService]; tests pass their own.
  AuthNotifier({
    AuthService? authService,
    NotificationService? notificationService,
    BiSignInService? biSignIn,
  }) : _authServiceOverride = authService,
       _notificationServiceOverride = notificationService,
       _biSignInOverride = biSignIn;

  final AuthService? _authServiceOverride;
  late AuthService _authService;

  /// The [NotificationService] supplied by a test, if any.
  final NotificationService? _notificationServiceOverride;

  /// Resolved on use, so constructing a notifier never builds the singleton
  /// (and the global Appwrite client behind it) until sign-out needs it.
  NotificationService get _notificationService =>
      _notificationServiceOverride ?? NotificationService();

  final BiSignInService? _biSignInOverride;

  /// Resolved on use, like [_notificationService].
  BiSignInService get _biSignIn =>
      _biSignInOverride ?? ref.read(biSignInServiceProvider);

  @override
  AuthState build() {
    _authService = _authServiceOverride ?? ref.watch(authServiceProvider);
    unawaited(_resolveSession());
    return const AuthState(isLoading: true);
  }

  Future<void> _checkAuthState() async {
    state = state.copyWith(isLoading: true, error: null);
    await _resolveSession();
  }

  /// The rest of [_checkAuthState], which [build] starts itself.
  Future<void> _resolveSession() async {
    try {
      // Future.sync: a call that throws at once must still reach the catch
      // below only after build() has returned, when `state` can be read.
      final user = await Future.sync(_authService.getCurrentUser);

      // If user exists, also load their complete profile
      if (user != null) {
        await _loadCompleteProfile(user.id);
      } else {
        // Server confirmed: no valid session exists
        state = state.copyWith(
          user: null,
          isAuthenticated: false,
          isLoading: false,
          hasProfile: false,
          isProfileComplete: false,
        );
      }
    } on NetworkException catch (e) {
      // Network unavailable — restore from local cache so the user
      // isn't logged out due to a transient connectivity issue.
      final cachedUser = await _authService.getCachedSessionUser();
      if (cachedUser != null) {
        logPrint('🔐 AuthProvider: Network error, restoring session from cache');
        state = state.copyWith(
          user: cachedUser,
          isAuthenticated: true,
          isLoading: false,
          hasProfile: false,
          isProfileComplete: false,
          error: e.message,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          error: e.message,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        isAuthenticated: false,
        hasProfile: false,
        isProfileComplete: false,
      );
    }
  }

  /// Loads complete user profile from database using RobustDocumentService
  Future<void> _loadCompleteProfile(String userId) async {
    try {
      logPrint('🔐 AuthProvider: Loading complete profile for userId: $userId');

      // Use RobustDocumentService to handle SDK issues
      final documentData = await db.getRow(
        databaseId: 'app',
        tableId: 'user',
        rowId: userId,
      );

      final profile = UserModel.fromMap(documentData.data);
      logPrint('🔐 AuthProvider: Profile loaded successfully: ${profile.name}');

      final hasProfile = true;
      final isProfileComplete =
          profile.campusId != null && profile.campusId!.isNotEmpty;

      state = state.copyWith(
        user: profile,
        isAuthenticated: true,
        isLoading: false,
        hasProfile: hasProfile,
        isProfileComplete: isProfileComplete,
      );
    } catch (e) {
      if (e.toString().contains('404')) {
        // Profile doesn't exist yet - user needs onboarding
        logPrint(
          '🔐 AuthProvider: Profile not found (404) - user needs onboarding',
        );

        // Get basic user info from auth service
        final basicUser = await _authService.getCurrentUser();

        state = state.copyWith(
          user: basicUser,
          isAuthenticated: true,
          isLoading: false,
          hasProfile: false,
          isProfileComplete: false,
        );
      } else if (e is NetworkException) {
        // Network error while loading profile — user is still authenticated,
        // just couldn't fetch full profile details right now.
        logPrint('🔐 AuthProvider: Network error loading profile: $e');
        rethrow; // Let _checkAuthState handle via NetworkException branch
      } else {
        logPrint('🔐 AuthProvider: Error loading profile: $e');
        // Keep the user authenticated — a profile fetch error is not a sign-out event.
        // The basic user object from the session check is sufficient for now.
        state = state.copyWith(
          isAuthenticated: true,
          isLoading: false,
          hasProfile: false,
          isProfileComplete: false,
          error: e.toString(),
        );
      }
    }
  }

  Future<void> sendMagicLink(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = await _authService.sendMagicLink(email);
      state = state.copyWith(isLoading: false, pendingUserId: userId);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        pendingUserId: null,
      );
      rethrow;
    }
  }

  Future<void> sendOtp(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final userId = await _authService.sendOtp(email);
      state = state.copyWith(isLoading: false, pendingUserId: userId);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        pendingUserId: null,
      );
      rethrow;
    }
  }

  Future<void> verifyMagicLink(String userId, String secret) async {
    logPrint('🔗 DEBUG: Starting verifyMagicLink with userId: $userId');
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authService.verifyMagicLink(userId, secret);
      logPrint('🔗 DEBUG: Magic link verification successful, user: ${user.email}');

      // After successful magic link verification, load complete profile
      await _loadCompleteProfile(user.id);

      // Clear pending userId
      state = state.copyWith(pendingUserId: null);
    } catch (e) {
      logPrint('🔗 DEBUG: Magic link verification failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> verifyOtp(String userId, String secret) async {
    logPrint('🔥 DEBUG: Starting verifyOtp with userId: $userId');
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authService.verifyOtp(userId, secret);
      logPrint('🔥 DEBUG: OTP verification successful, user: ${user.email}');

      // After successful OTP verification, load complete profile
      await _loadCompleteProfile(user.id);

      // Clear pending userId
      state = state.copyWith(pendingUserId: null);
    } catch (e) {
      logPrint('🔥 DEBUG: OTP verification failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> createProfile({
    required String name,
    String? phone,
    String? address,
    String? city,
    String? zipCode,
    String? campusId,
    List<String>? departments,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authService.createUserProfile(
        name: name,
        phone: phone,
        address: address,
        city: city,
        zipCode: zipCode,
        campusId: campusId,
        departments: departments,
      );

      final hasProfile = true;
      final isProfileComplete = campusId != null && campusId.isNotEmpty;

      state = state.copyWith(
        user: user,
        isLoading: false,
        hasProfile: hasProfile,
        isProfileComplete: isProfileComplete,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? address,
    String? city,
    String? zipCode,
    String? campusId,
    List<String>? departments,
    dynamic avatarFile, // XFile or File
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedUser = await _authService.updateUserProfile(
        name: name,
        phone: phone,
        address: address,
        city: city,
        zipCode: zipCode,
        campusId: campusId,
        departments: departments,
        avatarFile: avatarFile,
      );

      final hasProfile = true;
      final isProfileComplete =
          updatedUser.campusId != null && updatedUser.campusId!.isNotEmpty;

      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        hasProfile: hasProfile,
        isProfileComplete: isProfileComplete,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> updatePaymentInformation({
    required String bankAccount,
    String? swift,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedUser = await _authService.updatePaymentInformation(
        bankAccount: bankAccount,
        swift: swift,
      );

      state = state.copyWith(user: updatedUser, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await logout();
  }

  Future<void> logout() async {
    final userId = state.signedInUserId;
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Before the session goes: deleting this device's push target and
      // subscribers both require it.
      await _detachNotificationsForSignOut();
      await _authService.logout();
      // Clear JWT cache when user signs out
      state = const AuthState();
      await _forgetDeviceData(userId);
    } catch (e) {
      // The session survives and the student stays signed in, but the cleanup
      // above has detached this device. Clearing isLoading is what brings it
      // back: topicReconcileProvider reconciles again once the state is
      // signed in and no longer loading.
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  /// Forgets what [userId] kept on this device that the next person must not
  /// see: their big event trips (roommates' names, contact phones), the list
  /// of them and their checklist ticks (R17). After the state says signed
  /// out, so nothing fetched for them is saved again behind it. Never throws.
  Future<void> _forgetDeviceData(String? userId) async {
    if (userId == null || userId.isEmpty) return;
    try {
      await BigEventCache().clearAccount(userId);
    } catch (e) {
      logPrint('🔐 AuthProvider: big event data not cleared ($e)');
    }
  }

  /// Detaches this device from push notifications, waiting at most
  /// [kSignOutCleanupTimeout], and never throws.
  ///
  /// A cleanup failure must never leave a student unable to sign out.
  /// `clearToken` abandons a reconcile already running on this device rather
  /// than waiting for it, but none of its own requests has a timeout, so an
  /// unbounded wait could still hang sign-out indefinitely. Stopping early is
  /// safe: `clearToken` records the pending token invalidation before anything
  /// that can be cut short. What still needs the session is lost with it, but
  /// the invalidation needs none — it carries on in the background, and is
  /// retried at the next launch if it never succeeds.
  Future<void> _detachNotificationsForSignOut() async {
    try {
      await _notificationService.clearToken().timeout(
        kSignOutCleanupTimeout,
        onTimeout: () => logPrint(
          '🔐 AuthProvider: notification cleanup unfinished after '
          '${kSignOutCleanupTimeout.inSeconds}s; signing out anyway',
        ),
      );
    } catch (e) {
      logPrint('🔐 AuthProvider: notification cleanup failed ($e); signing out');
    }
  }

  /// Deletes every session on this device, signed in or not, so a sign-in
  /// can be tried again (the magic link screen's "clear session and retry").
  Future<void> clearSession() async {
    final userId = state.signedInUserId;
    state = state.copyWith(isLoading: true, error: null);

    try {
      // As on sign-out, and before the session goes for the same reason.
      // Without it the previous account's push target and live token stayed
      // on this device: it went on receiving that account's pushes, and the
      // next student's registration was refused with a 409 that no target of
      // theirs matched.
      await _detachNotificationsForSignOut();
      await _authService.clearSession();
      // Clear JWT cache when session is cleared
      state = const AuthState();
      await _forgetDeviceData(userId);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  /// Refresh complete profile (useful after updates)
  Future<void> refreshProfile() async {
    final currentUser = state.user;
    if (currentUser != null) {
      await _loadCompleteProfile(currentUser.id);
    }
  }

  /// Re-check auth state from the server, after a session was created or
  /// ended outside this notifier. A kept API token is dropped first.
  Future<void> refreshAuthState() async {
    clearAppwriteJwtCache();
    await _checkAuthState();
  }

  /// Signs in with the student's BI account (see [BiSignInService.signIn]).
  ///
  /// A cancelled sheet or a BI refusal leaves a signed-in student signed in.
  /// Once BI answers with credentials, the current session is replaced: a
  /// signed-in student's device is detached from push notifications first,
  /// as on sign-out, and the state is re-read afterwards, also when the new
  /// session could not be created and the student is left signed out.
  Future<BiSignInOutcome> signInWithBi() async {
    var sessionReplaced = false;
    final outcome = await _biSignIn.signIn(
      beforeSessionSwitch: () async {
        sessionReplaced = true;
        if (state.isAuthenticated) await _detachNotificationsForSignOut();
      },
    );
    if (outcome is BiSignedIn || sessionReplaced) await refreshAuthState();
    return outcome;
  }
}

// Helper providers for simplified access
final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.isAuthenticated;
});

final hasProfileProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.hasProfile;
});

final isProfileCompleteProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.isProfileComplete;
});

final needsOnboardingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.needsOnboarding;
});
