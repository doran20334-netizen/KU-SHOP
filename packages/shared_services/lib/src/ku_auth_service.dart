import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:ku_core/ku_core.dart';
import 'package:ku_shared_models/ku_shared_models.dart';
import 'ku_firebase_client.dart';

class KuAuthService {
  FirebaseAuth get _auth => KuFirebaseClient.auth;
  FirebaseFirestore get _db => KuFirebaseClient.firestore;

  Stream<User?> authStateChanges() {
    if (!KuFirebaseClient.isInitialized) return const Stream.empty();
    return _auth.authStateChanges();
  }

  User? get currentFirebaseUser =>
      KuFirebaseClient.isInitialized ? _auth.currentUser : null;

  Future<KuUser?> fetchCurrentProfile() async {
    final user = currentFirebaseUser;
    if (user == null) return null;
    final snap = await _db.collection('users').doc(user.uid).get();
    if (!snap.exists || snap.data() == null) {
      return KuUser(
        uid: user.uid,
        fullName: user.displayName ?? '',
        email: user.email ?? '',
        phone: user.phoneNumber ?? '',
        role: KuUserRole.customer,
      );
    }
    return KuUser.fromMap(user.uid, snap.data()!);
  }

  Future<KuUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final profile = await fetchCurrentProfile();
      if (profile != null) return profile;
      return KuUser(
        uid: cred.user!.uid,
        fullName: cred.user!.displayName ?? '',
        email: cred.user!.email ?? email.trim(),
        phone: cred.user!.phoneNumber ?? '',
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<KuUser> registerWithEmail({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String defaultGovernorate = 'baghdad',
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(fullName.trim());

      // Security invariant: self-registration ALWAYS assigns 'customer' role
      // and a mandatory unique customer ID (KU-C-XXXXXX).
      final profile = KuUser(
        uid: cred.user!.uid,
        publicId: KuIdGenerator.customerId(),
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: KuUserRole.customer,
        status: 'active',
        defaultGovernorate: defaultGovernorate,
      );
      await _db.collection('users').doc(profile.uid).set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return profile;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<KuUser> signInWithGoogle() async {
    try {
      final provider = GoogleAuthProvider();
      final cred = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      final user = cred.user!;
      final docRef = _db.collection('users').doc(user.uid);
      final snap = await docRef.get();
      if (snap.exists && snap.data() != null) {
        final existing = KuUser.fromMap(user.uid, snap.data()!);
        if (existing.publicId.isEmpty) {
          final generated = existing.role.isAdminLevel
              ? KuIdGenerator.adminId()
              : (existing.role == KuUserRole.merchant
                  ? KuIdGenerator.merchantId()
                  : KuIdGenerator.customerId());
          await docRef.update({'publicId': generated});
          return existing.copyWith(publicId: generated);
        }
        return existing;
      }
      final profile = KuUser(
        uid: user.uid,
        publicId: KuIdGenerator.customerId(),
        fullName: user.displayName ?? 'مستخدم كيو شوب',
        email: user.email ?? '',
        phone: user.phoneNumber ?? '',
        avatarUrl: user.photoURL,
        role: KuUserRole.customer,
      );
      await docRef.set({
        ...profile.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return profile;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
    required String defaultGovernorate,
  }) async {
    await _auth.currentUser?.updateDisplayName(fullName.trim());
    await _db.collection('users').doc(uid).update({
      'fullName': fullName.trim(),
      'phone': phone.trim(),
      'defaultGovernorate': defaultGovernorate,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> signOut() async {
    if (KuFirebaseClient.isInitialized) {
      await _auth.signOut();
    }
  }

  Future<void> deleteAccount() async {
    final user = currentFirebaseUser;
    if (user == null) return;
    await user.delete();
  }

  KuFailure _mapAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'invalid-credential' => const KuFailure(
          code: 'invalid-credential',
          messageAr: 'بيانات الدخول غير صحيحة، يرجى التحقق والمحاولة مجدداً.',
          messageEn: 'Invalid credentials. Please check and try again.',
        ),
      'email-already-in-use' => const KuFailure(
          code: 'email-already-in-use',
          messageAr: 'هذا البريد الإلكتروني مسجل مسبقاً.',
          messageEn: 'This email address is already registered.',
        ),
      'weak-password' => const KuFailure(
          code: 'weak-password',
          messageAr: 'كلمة المرور ضعيفة جداً، اختر كلمة مرور أقوى.',
          messageEn: 'Password is too weak.',
        ),
      'too-many-requests' => const KuFailure(
          code: 'too-many-requests',
          messageAr: 'محاولات كثيرة جداً، يرجى الانتظار قليلاً ثم المحاولة.',
          messageEn: 'Too many attempts. Please wait and try again.',
        ),
      _ => KuFailure(
          code: e.code,
          messageAr: 'حدث خطأ في المصادقة (${e.code}).',
          messageEn: e.message ?? 'Authentication error (${e.code}).',
        ),
    };
  }
}
