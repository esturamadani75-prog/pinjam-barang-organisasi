import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../admin/admin_shell.dart';
import '../member/member_shell.dart';
import 'login_screen.dart';

/// Pintu masuk aplikasi.
///
/// Belum login → halaman login. Sudah login → baca `users/{uid}`:
/// role `admin` membuka panel admin, selain itu halaman anggota.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _GateMessage(message: 'Memuat...');
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return _RoleGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  const _RoleGate({super.key, required this.uid});

  final String uid;

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  late final Stream<AppUser?> _profile =
      AuthService.instance.profileStream(widget.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _profile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _GateMessage(
            message: 'Profil tidak bisa dibaca.\n'
                '${AuthService.errorMessage(snapshot.error!)}',
            showLogout: true,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _GateMessage(message: 'Memuat profil...');
        }
        final profile = snapshot.data;
        if (profile == null) {
          // Terjadi sesaat setelah registrasi, atau jika akun dibuat di
          // Console tanpa dokumen users/{uid}.
          return const _GateMessage(
            message: 'Menyiapkan akun...',
            showLogout: true,
          );
        }
        return profile.isAdmin ? const AdminShell() : const MemberShell();
      },
    );
  }
}

class _GateMessage extends StatelessWidget {
  const _GateMessage({required this.message, this.showLogout = false});

  final String message;
  final bool showLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(message, textAlign: TextAlign.center),
              if (showLogout) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: AuthService.instance.logout,
                  child: const Text('Keluar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
