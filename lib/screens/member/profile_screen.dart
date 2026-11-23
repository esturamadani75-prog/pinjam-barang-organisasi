import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../services/auth_service.dart';

/// Profil akun yang sedang masuk dan tombol keluar.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Stream<AppUser?>? _profile;

  @override
  void initState() {
    super.initState();
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) _profile = AuthService.instance.profileStream(uid);
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu masuk lagi untuk meminjam barang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yes == true) await AuthService.instance.logout();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Warna diambil dari tema aktif, jadi halaman ini tidak bergantung
    // pada file tema yang dibuat Estu sehari sesudahnya.
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: StreamBuilder<AppUser?>(
        stream: _profile,
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final name = profile?.name ?? '';
          final initial = name.isEmpty ? '?' : name[0].toUpperCase();

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: colors.primary,
                  child: Text(
                    initial,
                    style: textTheme.headlineMedium
                        ?.copyWith(color: colors.onPrimary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name.isEmpty ? 'Memuat...' : name,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.white,
                elevation: 0,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email'),
                      subtitle: Text(profile?.email ?? '-'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.badge_outlined),
                      title: const Text('Peran'),
                      subtitle: Text(profile?.roleLabel ?? '-'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _confirmLogout,
                icon: Icon(Icons.logout, color: colors.error),
                label: Text('Keluar', style: TextStyle(color: colors.error)),
              ),
            ],
          );
        },
      ),
    );
  }
}
