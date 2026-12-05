import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/gradient_header.dart';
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
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Keluar dari akun?'),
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
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          GradientHeader(
            title: 'Dashboard Admin',
            subtitle: 'Ringkasan inventaris dan peminjaman',
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppTheme.primary,
              ),
            ),
            trailing: IconButton(
              tooltip: 'Keluar',
              color: Colors.white,
              icon: const Icon(Icons.logout_rounded),
              onPressed: _confirmLogout,
            ),
            bottom: StreamBuilder<ItemSummary>(
              stream: _items,
              builder: (context, snapshot) {
                final data = snapshot.data;
                return Row(
                  children: [
                    Expanded(
                      child: HeaderStat(
                        label: 'Jenis barang',
                        value: data == null ? '-' : '${data.itemTypes}',
                        icon: Icons.category_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: HeaderStat(
                        label: 'Stok tersedia',
                        value: data == null
                            ? '-'
                            : '${data.availableStock} / ${data.totalStock}',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: StreamBuilder<BorrowingSummary>(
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
                    Text(
                      'Aktivitas peminjaman',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _StatGrid(
                      stats: [
                        _Stat(
                          'Menunggu persetujuan',
                          data?.pending,
                          Icons.hourglass_top_rounded,
                          AppTheme.warning,
                        ),
                        _Stat(
                          'Sedang dipinjam',
                          data?.active,
                          Icons.assignment_turned_in_outlined,
                          AppTheme.success,
                        ),
                        _Stat(
                          'Menunggu cek kembali',
                          data?.returnRequested,
                          Icons.move_to_inbox_rounded,
                          AppTheme.primary,
                        ),
                        _Stat(
                          'Terlambat kembali',
                          data?.overdue,
                          Icons.warning_amber_rounded,
                          AppTheme.danger,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Pengajuan terbaru',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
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
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.primary.withValues(
                                  alpha: 0.1,
                                ),
                                child: Text(
                                  b.borrowerName.isEmpty
                                      ? '?'
                                      : b.borrowerName[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: AppTheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              title: Text(
                                '${b.borrowerName} · ${b.itemName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${b.quantity} unit · '
                                '${AppDateUtils.formatRange(b.borrowDate, b.dueDate)}',
                              ),
                              trailing: StatusBadge(status: b.status),
                            ),
                          ),
                        ),
                    if (data != null && data.pending > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Proses pengajuan di tab Peminjaman.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat(this.label, this.value, this.icon, this.color);

  final String label;
  final int? value;
  final IconData icon;
  final Color color;
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});

  final List<_Stat> stats;

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: AppTheme.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: stat.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(stat.icon, color: stat.color, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stat.value == null ? '-' : '${stat.value}',
                        style: textTheme.titleLarge?.copyWith(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(stat.label, maxLines: 2, style: textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
