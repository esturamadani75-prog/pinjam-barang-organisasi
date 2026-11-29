import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';

/// Daftar inventaris di panel admin: tambah, ubah, dan hapus barang.
class ManageItemsScreen extends StatefulWidget {
  const ManageItemsScreen({super.key});

  @override
  State<ManageItemsScreen> createState() => _ManageItemsScreenState();
}

class _ManageItemsScreenState extends State<ManageItemsScreen> {
  late final Stream<List<Item>> _items = ItemService.instance.streamItems();

  Future<void> _delete(Item item) async {
    final messenger = ScaffoldMessenger.of(context);
    if (item.borrowedCount > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${item.name} tidak bisa dihapus: ${item.borrowedCount} unit '
            'masih dipinjam.',
          ),
        ),
      );
      return;
    }

    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('${item.name} akan dihapus dari inventaris.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes != true) return;

    try {
      await ItemService.instance.deleteItem(item.id);
      messenger.showSnackBar(
        SnackBar(content: Text('${item.name} dihapus.')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Barang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.itemForm),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: StreamBuilder<List<Item>>(
        stream: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Gagal memuat barang.\n${snapshot.error}',
            );
          }
          if (!snapshot.hasData) return const LoadingView();

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyState(
              message: 'Belum ada barang. Tekan Tambah untuk mengisi inventaris.',
            );
          }

          return ListView.separated(
            // Ruang bawah supaya kartu terakhir tidak tertutup tombol Tambah.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return ItemCard(
                item: item,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.itemForm,
                  arguments: item,
                ),
                trailing: IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                  onPressed: () => _delete(item),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
