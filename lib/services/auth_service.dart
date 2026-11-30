import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/auth_error.dart';
import '../models/app_user.dart';

/// Semua urusan akun: daftar, masuk, keluar, reset password, dan profil
/// di koleksi `users`.
///
/// Halaman tidak memanggil FirebaseAuth langsung; cukup lewat
/// `AuthService.instance`.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Membuat akun di Firebase Authentication lalu dokumen `users/{uid}`
  /// dengan role `member`. Akun admin diatur pengurus lewat Console.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) return;

    final profile = AppUser(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
    );
    await _users.doc(user.uid).set(profile.toMap());
    await user.updateDisplayName(name.trim());
  }

  Future<void> login({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() => _auth.signOut();

  /// Mengirim email berisi tautan untuk membuat password baru.
  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<AppUser?> getProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    final data = doc.data();
    return data == null ? null : AppUser.fromMap(doc.id, data);
  }

  /// Profil yang selalu mengikuti perubahan di Firestore (misalnya role).
  Stream<AppUser?> profileStream(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : AppUser.fromMap(doc.id, data);
    });
  }

  /// Mengubah error dari Firebase menjadi pesan yang bisa ditampilkan.
  static String errorMessage(Object error) {
    if (error is FirebaseAuthException) return authErrorMessage(error.code);
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'Akses ditolak. Pastikan akunmu punya hak untuk aksi ini.';
      }
      if (error.code == 'unavailable') {
        return 'Server tidak bisa dihubungi. Periksa koneksi internet.';
      }
      return error.message ?? error.code;
    }
    return error.toString();
  }
}
