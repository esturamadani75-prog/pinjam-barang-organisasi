import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';

/// Daftar inventaris di panel admin.
class ManageItemsScreen extends StatefulWidget {
  const ManageItemsScreen({super.key});

  @override
  State<ManageItemsScreen> createState() => _ManageItemsScreenState();
}

class _ManageItemsScreenState extends State<ManageItemsScreen> {
  late final Stream<List<Item>> _items = ItemService.instance.streamItems();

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
              message:
                  'Belum ada barang. Tekan Tambah untuk mengisi inventaris.',
            );
          }

          return ListView.separated(
            // Ruang bawah supaya kartu terakhir tidak tertutup tombol Tambah.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => ItemCard(item: items[index]),
          );
        },
      ),
    );
  }
}
