import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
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
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu masuk lagi untuk meminjam barang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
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
    return Scaffold(
      body: StreamBuilder<AppUser?>(
        stream: _profile,
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final name = profile?.name ?? '';
          final initial = name.isEmpty ? '?' : name[0].toUpperCase();

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              GradientHeader(
                title: name.isEmpty ? 'Memuat...' : name,
                subtitle: profile?.roleLabel ?? '',
                leading: CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Column(
                        children: [
                          _InfoTile(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: profile?.email ?? '-',
                          ),
                          const Divider(height: 1, indent: 64),
                          _InfoTile(
                            icon: Icons.badge_outlined,
                            label: 'Peran',
                            value: profile?.roleLabel ?? '-',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Card(
                      child: _InfoTile(
                        icon: Icons.info_outline_rounded,
                        label: 'Aturan pinjam',
                        value: 'Maksimal 7 hari. Kembalikan barang lewat '
                            'tab Riwayat, lalu tunggu konfirmasi admin.',
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.danger,
                        side: BorderSide(
                          color: AppTheme.danger.withValues(alpha: 0.4),
                        ),
                      ),
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Keluar'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primary, size: 20),
      ),
      title: Text(label, style: Theme.of(context).textTheme.bodySmall),
      subtitle: Text(
        value,
        style: const TextStyle(
          color: AppTheme.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
