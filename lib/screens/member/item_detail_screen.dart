import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_image.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';

/// Detail satu barang dan tombol untuk mengajukan peminjaman.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late final Stream<Item?> _item =
      ItemService.instance.streamItem(widget.itemId);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Item?>(
      stream: _item,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: EmptyState(
              icon: Icons.error_outline,
              message: 'Gagal memuat barang.\n${snapshot.error}',
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const LoadingView(),
          );
        }
        final item = snapshot.data;
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const EmptyState(
              icon: Icons.delete_outline,
              message: 'Barang ini sudah dihapus dari inventaris.',
            ),
          );
        }
        return _DetailView(item: item);
      },
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.navy,
            title: const Text('Detail Barang'),
            flexibleSpace: FlexibleSpaceBar(
              background: ItemImage(
                item: item,
                width: width,
                height: 320,
                radius: 0,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Tag(
                        icon: Icons.category_outlined,
                        text: item.category,
                        color: colors.primary,
                      ),
                      _Tag(
                        icon: Icons.verified_outlined,
                        text: 'Kondisi ${item.condition}',
                        color: AppTheme.accent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.name,
                    style: textTheme.headlineSmall?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _StockBox(
                          label: 'Tersedia',
                          value: item.availableStock,
                          highlight: item.isAvailable,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StockBox(
                          label: 'Total stok',
                          value: item.totalStock,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StockBox(
                          label: 'Sedang dipinjam',
                          value: item.borrowedCount,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Deskripsi',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description.isEmpty
                        ? 'Belum ada deskripsi.'
                        : item.description,
                    style: textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule_rounded, color: colors.primary),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Lama pinjam maksimal 7 hari. Pengajuan diproses '
                            'admin sebelum barang diambil.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppTheme.line)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: FilledButton.icon(
              onPressed: item.isAvailable
                  ? () => Navigator.pushNamed(
                        context,
                        AppRoutes.borrowForm,
                        arguments: item,
                      )
                  : null,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text(
                item.isAvailable ? 'Ajukan Peminjaman' : 'Stok sedang habis',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StockBox extends StatelessWidget {
  const _StockBox({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: highlight
            ? colors.primary.withValues(alpha: 0.08)
            : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: highlight ? colors.primary : AppTheme.navy,
                ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
