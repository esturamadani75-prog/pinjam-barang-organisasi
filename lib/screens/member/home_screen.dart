import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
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
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Halo, $name',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              const Text('Mau pinjam apa untuk kegiatan hari ini?'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      label: 'Jenis barang',
                      value: '${items.length}',
                      icon: Icons.category_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      label: 'Stok tersedia',
                      value: '$totalAvailable',
                      icon: Icons.inventory_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _ActiveBorrowingCard(stream: _myBorrowings)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Barang tersedia',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              if (available.isEmpty)
                const EmptyState(message: 'Belum ada barang yang tersedia.')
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
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Jumlah peminjaman milik anggota yang masih menunggu atau sedang dipinjam.
class _ActiveBorrowingCard extends StatelessWidget {
  const _ActiveBorrowingCard({required this.stream});

  final Stream<List<Borrowing>>? stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Borrowing>>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.where((b) => b.isActive).length;
        return _SummaryCard(
          label: 'Peminjaman aktif',
          value: count == null ? '-' : '$count',
          icon: Icons.assignment_outlined,
        );
      },
    );
  }
}
