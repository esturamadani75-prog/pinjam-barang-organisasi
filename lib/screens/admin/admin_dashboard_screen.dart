import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../services/auth_service.dart';
import '../../services/dashboard_service.dart';

/// Dashboard admin: ringkasan inventaris dan aktivitas peminjaman.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final Stream<ItemSummary> _items = DashboardService.instance
      .itemSummary();
  late final Stream<BorrowingSummary> _borrowings = DashboardService.instance
      .borrowingSummary();

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StreamBuilder<ItemSummary>(
            stream: _items,
            builder: (context, snapshot) {
              final data = snapshot.data;
              return _StatGrid(
                stats: [
                  _Stat(
                    'Jenis barang',
                    data?.itemTypes,
                    Icons.category_outlined,
                  ),
                  _Stat(
                    'Stok tersedia',
                    data?.availableStock,
                    Icons.inventory_outlined,
                    suffix: data == null ? '' : ' / ${data.totalStock}',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          StreamBuilder<BorrowingSummary>(
            stream: _borrowings,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return EmptyState(
                  icon: Icons.error_outline,
                  message: 'Gagal memuat peminjaman.\n${snapshot.error}',
                );
              }
              final data = snapshot.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StatGrid(
                    stats: [
                      _Stat(
                        'Menunggu persetujuan',
                        data?.pending,
                        Icons.hourglass_top,
                      ),
                      _Stat(
                        'Sedang dipinjam',
                        data?.active,
                        Icons.assignment_turned_in_outlined,
                      ),
                      _Stat(
                        'Terlambat kembali',
                        data?.overdue,
                        Icons.warning_amber_rounded,
                        danger: (data?.overdue ?? 0) > 0,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Pengajuan terbaru',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  if (data == null)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: LoadingView(),
                    )
                  else if (data.latestPending.isEmpty)
                    const EmptyState(
                      icon: Icons.check_circle_outline,
                      message: 'Tidak ada pengajuan yang menunggu.',
                    )
                  else
                    for (final b in data.latestPending)
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        child: ListTile(
                          title: Text('${b.borrowerName} · ${b.itemName}'),
                          subtitle: Text(
                            '${b.quantity} unit · '
                            '${AppDateUtils.formatRange(b.borrowDate, b.dueDate)}',
                          ),
                          trailing: StatusBadge(status: b.status),
                        ),
                      ),
                  if (data != null && data.pending > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Proses pengajuan di tab Peminjaman.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat(
    this.label,
    this.value,
    this.icon, {
    this.suffix = '',
    this.danger = false,
  });

  final String label;
  final int? value;
  final IconData icon;
  final String suffix;
  final bool danger;
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final List<_Stat> stats;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // Dua kartu per baris: lebar layar dikurangi padding halaman (2 x 16)
    // dan jarak antarkartu (12).
    final cardWidth = (MediaQuery.sizeOf(context).width - 32 - 12) / 2;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final stat in stats)
          Container(
            width: cardWidth,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  stat.icon,
                  color: stat.danger ? AppTheme.danger : colors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  stat.value == null ? '-' : '${stat.value}${stat.suffix}',
                  style: textTheme.headlineSmall?.copyWith(
                    color: stat.danger ? AppTheme.danger : AppTheme.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(stat.label, style: textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}
