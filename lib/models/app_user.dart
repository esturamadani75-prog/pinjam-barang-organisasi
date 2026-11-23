import 'package:cloud_firestore/cloud_firestore.dart';

/// Model koleksi `users`. ID dokumen sama dengan UID Firebase Authentication.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.role = roleMember,
    this.createdAt,
  });

  static const String roleAdmin = 'admin';
  static const String roleMember = 'member';

  final String uid;
  final String name;
  final String email;
  final String role;
  final DateTime? createdAt;

  bool get isAdmin => role == roleAdmin;

  String get roleLabel => isAdmin ? 'Admin / Pengurus' : 'Anggota';

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) => AppUser(
        uid: uid,
        name: map['name']?.toString() ?? '',
        email: map['email']?.toString() ?? '',
        role: map['role']?.toString() ?? roleMember,
        createdAt: (map['created_at'] as Timestamp?)?.toDate(),
      );

  /// Dipakai saat registrasi. Firestore rules hanya mengizinkan role `member`.
  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'created_at': FieldValue.serverTimestamp(),
      };
}
