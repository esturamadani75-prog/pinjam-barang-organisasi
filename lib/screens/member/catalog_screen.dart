import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/loading_view.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';

/// Katalog seluruh inventaris dengan pencarian nama, filter kategori,
/// dan pilihan untuk menampilkan barang yang tersedia saja.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final Stream<List<Item>> _items = ItemService.instance.streamItems();
  final _searchController = TextEditingController();
  String _query = '';
  String? _category; // null = semua kategori
  bool _availableOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Item> _filter(List<Item> items) {
    final query = _query.trim().toLowerCase();
    return items.where((item) {
      final matchesQuery =
          query.isEmpty || item.name.toLowerCase().contains(query);
      final matchesCategory = _category == null || item.category == _category;
      final matchesStock = !_availableOnly || item.isAvailable;
      return matchesQuery && matchesCategory && matchesStock;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Barang')),
      body: StreamBuilder<List<Item>>(
        stream: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.error_outline,
              message: 'Gagal memuat katalog.\n${snapshot.error}',
            );
          }
          if (!snapshot.hasData) return const LoadingView();

          final items = snapshot.data!;
          final categories = items.map((item) => item.category).toSet().toList()
            ..sort();
          final filtered = _filter(items);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Cari nama barang',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          ),
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('Tersedia saja'),
                        selected: _availableOnly,
                        onSelected: (value) =>
                            setState(() => _availableOnly = value),
                      ),
                    ),
                    _CategoryChip(
                      label: 'Semua',
                      selected: _category == null,
                      onSelected: () => setState(() => _category = null),
                    ),
                    for (final category in categories)
                      _CategoryChip(
                        label: category,
                        selected: _category == category,
                        onSelected: () => setState(() => _category = category),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(
                  '${filtered.length} barang',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off,
                        message: 'Barang tidak ditemukan.',
                        actionLabel: 'Reset filter',
                        onAction: () {
                          _clearSearch();
                          setState(() {
                            _category = null;
                            _availableOnly = false;
                          });
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return ItemCard(
                            item: item,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.itemDetail,
                              arguments: item.id,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
