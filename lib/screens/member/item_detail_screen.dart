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
    final width = MediaQuery.sizeOf(context).width - 32;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Barang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ItemImage(item: item, width: width, height: 200),
          const SizedBox(height: 16),
          Text(
            item.name,
            style: textTheme.headlineSmall?.copyWith(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(item.category)),
              Chip(label: Text('Kondisi: ${item.condition}')),
            ],
          ),
          const SizedBox(height: 16),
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
                child: _StockBox(label: 'Total stok', value: item.totalStock),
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
          const SizedBox(height: 16),
          Text(
            'Deskripsi',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(item.description.isEmpty ? '-' : item.description),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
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
      padding: const EdgeInsets.symmetric(vertical: 12),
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
