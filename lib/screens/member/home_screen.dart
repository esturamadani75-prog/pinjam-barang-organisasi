import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/borrowing.dart';
import '../../models/item.dart';
import '../../services/auth_service.dart';
import '../../services/borrowing_service.dart';
import '../../services/item_service.dart';

/// Beranda anggota: sapaan, ringkasan, dan barang yang bisa dipinjam.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Stream disimpan di State supaya tidak dibuat ulang setiap build.
  late final Stream<List<Item>> _items = ItemService.instance.streamItems();
  Stream<List<Borrowing>>? _myBorrowings;

  @override
  void initState() {
    super.initState();
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      _myBorrowings = BorrowingService.instance.streamMyBorrowings(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final name = (user?.displayName?.isNotEmpty ?? false)
        ? user!.displayName!
        : 'Anggota';
    final initial = name[0].toUpperCase();

    return Scaffold(
      body: StreamBuilder<List<Item>>(
        stream: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Gagal memuat data barang.\n${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const LoadingView(message: 'Memuat inventaris...');
          }

          final items = snapshot.data!;
          final available = items.where((item) => item.isAvailable).toList();
          final totalAvailable =
              items.fold<int>(0, (sum, item) => sum + item.availableStock);

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              GradientHeader(
                title: 'Halo, $name',
                subtitle: 'Mau pinjam apa untuk kegiatan hari ini?',
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
                bottom: Row(
                  children: [
                    Expanded(
                      child: HeaderStat(
                        label: 'Jenis barang',
                        value: '${items.length}',
                        icon: Icons.category_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: HeaderStat(
                        label: 'Stok tersedia',
                        value: '$totalAvailable',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActiveBorrowingStat(stream: _myBorrowings),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _OverdueBanner(stream: _myBorrowings),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Barang tersedia',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.navy,
                                ),
                          ),
                        ),
                        Text(
                          '${available.length} barang',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (available.isEmpty)
                      const EmptyState(
                        message: 'Belum ada barang yang tersedia.',
                      )
                    else
                      for (final item in available) ...[
                        ItemCard(
                          item: item,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.itemDetail,
                            arguments: item.id,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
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

/// Jumlah peminjaman milik anggota yang masih menunggu atau sedang dipinjam.
class _ActiveBorrowingStat extends StatelessWidget {
  const _ActiveBorrowingStat({required this.stream});

  final Stream<List<Borrowing>>? stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Borrowing>>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.where((b) => b.isActive).length;
        return HeaderStat(
          label: 'Pinjaman aktif',
          value: count == null ? '-' : '$count',
          icon: Icons.assignment_outlined,
        );
      },
    );
  }
}

/// Pengingat merah bila ada barang yang sudah lewat batas pengembalian.
/// Tidak tampil apa-apa kalau semua pinjaman masih aman.
class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner({required this.stream});

  final Stream<List<Borrowing>>? stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Borrowing>>(
      stream: stream,
      builder: (context, snapshot) {
        final overdue =
            snapshot.data?.where((b) => b.isOverdue).length ?? 0;
        if (overdue == 0) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.danger.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppTheme.radius),
            border: Border.all(
              color: AppTheme.danger.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppTheme.danger),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$overdue barang sudah lewat batas kembali. Buka tab '
                  'Riwayat lalu tekan "Kembalikan Barang".',
                  style: const TextStyle(color: AppTheme.danger),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
