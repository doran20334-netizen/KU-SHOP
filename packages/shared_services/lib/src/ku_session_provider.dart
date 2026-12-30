import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_auth_service.dart';
import 'ku_firebase_client.dart';

class KuSessionState {
  final KuUser? user;
  final bool isInitializing;
  final bool isBusy;
  final KuFailure? error;

  const KuSessionState({
    this.user,
    this.isInitializing = true,
    this.isBusy = false,
    this.error,
  });

  bool get isAuthenticated => user != null;
  bool get isSuspended => user?.isSuspended ?? false;

  /// Strict role verification against server-loaded user profile.
  bool hasAnyRole(Set<KuUserRole> allowedRoles) {
    final u = user;
    if (u == null || u.isSuspended) return false;
    return allowedRoles.contains(u.role);
  }

  KuSessionState copyWith({
    KuUser? user,
    bool clearUser = false,
    bool? isInitializing,
    bool? isBusy,
    KuFailure? error,
    bool clearError = false,
  }) {
    return KuSessionState(
      user: clearUser ? null : (user ?? this.user),
      isInitializing: isInitializing ?? this.isInitializing,
      isBusy: isBusy ?? this.isBusy,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class KuSessionNotifier extends StateNotifier<KuSessionState> {
  final KuAuthService _authService;
  StreamSubscription<User?>? _authSub;

  KuSessionNotifier(this._authService) : super(const KuSessionState()) {
    _bootstrap();
  }

  void _bootstrap() {
    _authSub = _authService.authStateChanges().listen((fbUser) async {
      if (fbUser == null) {
        state = state.copyWith(clearUser: true, isInitializing: false);
        return;
      }
      try {
        final profile = await _authService.fetchCurrentProfile();
        state = state.copyWith(
          user: profile,
          isInitializing: false,
          clearError: true,
        );
      } catch (_) {
        state = state.copyWith(isInitializing: false);
      }
    });

    // Only exit init state synchronously in unit tests where Firebase isn't initialized.
    if (!KuFirebaseClient.isInitialized) {
      state = state.copyWith(isInitializing: false);
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final profile = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      state = state.copyWith(user: profile, isBusy: false);
      return true;
    } on KuFailure catch (f) {
      state = state.copyWith(isBusy: false, error: f);
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        error: const KuFailure(
          code: 'unknown',
          messageAr: 'تعذر تسجيل الدخول حالياً، يرجى المحاولة لاحقاً.',
          messageEn: 'Unable to sign in right now. Please try again later.',
        ),
      );
      return false;
    }
  }

  Future<bool> registerWithEmail({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String defaultGovernorate = 'baghdad',
  }) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final profile = await _authService.registerWithEmail(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        defaultGovernorate: defaultGovernorate,
      );
      state = state.copyWith(user: profile, isBusy: false);
      return true;
    } on KuFailure catch (f) {
      state = state.copyWith(isBusy: false, error: f);
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        error: const KuFailure(
          code: 'register-failed',
          messageAr: 'تعذر إنشاء الحساب حالياً.',
          messageEn: 'Unable to create account right now.',
        ),
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final profile = await _authService.signInWithGoogle();
      state = state.copyWith(user: profile, isBusy: false);
      return true;
    } on KuFailure catch (f) {
      state = state.copyWith(isBusy: false, error: f);
      return false;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        error: const KuFailure(
          code: 'google-auth-failed',
          messageAr: 'لم يكتمل تسجيل الدخول عبر Google.',
          messageEn: 'Google sign-in did not complete.',
        ),
      );
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await _authService.sendPasswordReset(email);
      state = state.copyWith(isBusy: false);
      return true;
    } on KuFailure catch (f) {
      state = state.copyWith(isBusy: false, error: f);
      return false;
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    required String defaultGovernorate,
  }) async {
    final current = state.user;
    if (current == null) return;
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await _authService.updateProfile(
        uid: current.uid,
        fullName: fullName,
        phone: phone,
        defaultGovernorate: defaultGovernorate,
      );
      state = state.copyWith(
        isBusy: false,
        user: current.copyWith(
          fullName: fullName,
          phone: phone,
          defaultGovernorate: defaultGovernorate,
        ),
      );
    } catch (_) {
      state = state.copyWith(isBusy: false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = const KuSessionState(isInitializing: false);
  }

  Future<bool> deleteAccount() async {
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      await _authService.deleteAccount();
      state = const KuSessionState(isInitializing: false);
      return true;
    } catch (_) {
      state = state.copyWith(
        isBusy: false,
        error: const KuFailure(
          code: 'reauth-required',
          messageAr: 'يرجى تسجيل الدخول مجدداً قبل حذف الحساب لأسباب أمنية.',
          messageEn: 'Please re-authenticate before deleting your account.',
        ),
      );
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

final kuAuthServiceProvider = Provider<KuAuthService>((ref) => KuAuthService());

final kuSessionProvider =
    StateNotifierProvider<KuSessionNotifier, KuSessionState>(
  (ref) => KuSessionNotifier(ref.watch(kuAuthServiceProvider)),
);
