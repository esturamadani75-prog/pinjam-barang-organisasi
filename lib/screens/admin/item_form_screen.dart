import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../../services/item_service.dart';

/// Form tambah barang (item null) atau ubah barang (item terisi).
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});

  /// Null berarti menambah barang baru.
  final Item? item;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _totalController;
  late final TextEditingController _imageController;
  late String _category;
  late String _condition;
  bool _saving = false;

  bool get _isEdit => widget.item != null;

  /// Kategori dari data lama tetap muncul walau tidak ada di daftar baku.
  List<String> get _categoryOptions {
    final current = widget.item?.category;
    return [
      ...Item.categories,
      if (current != null && current.isNotEmpty && !Item.categories.contains(current))
        current,
    ];
  }

  List<String> get _conditionOptions {
    final current = widget.item?.condition;
    return [
      ...Item.conditions,
      if (current != null && current.isNotEmpty && !Item.conditions.contains(current))
        current,
    ];
  }

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController =
        TextEditingController(text: item?.description ?? '');
    _totalController =
        TextEditingController(text: item == null ? '' : '${item.totalStock}');
    _imageController = TextEditingController(text: item?.imageUrl ?? '');
    _category = (item?.category.isNotEmpty ?? false)
        ? item!.category
        : Item.categories.first;
    _condition = (item?.condition.isNotEmpty ?? false)
        ? item!.condition
        : Item.conditions.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _totalController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  String? _validateTotal(String? value) {
    final total = int.tryParse(value?.trim() ?? '');
    if (total == null) return 'Total stok wajib diisi angka';
    if (total < 1) return 'Total stok minimal 1';
    final borrowed = widget.item?.borrowedCount ?? 0;
    if (total < borrowed) {
      return 'Tidak boleh kurang dari $borrowed unit yang sedang dipinjam';
    }
    return null;
  }

  String? _validateImageUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return 'URL harus diawali http:// atau https://';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final total = int.parse(_totalController.text.trim());
    final old = widget.item;
    // Stok tersedia ikut bergeser sebesar selisih total stok, sehingga
    // jumlah unit yang sedang dipinjam tetap sama.
    final available = old == null ? total : total - old.borrowedCount;

    final item = Item(
      id: old?.id ?? '',
      name: _nameController.text.trim(),
      category: _category,
      description: _descriptionController.text.trim(),
      totalStock: total,
      availableStock: available,
      condition: _condition,
      imageUrl: _imageController.text.trim(),
      createdAt: old?.createdAt,
    );

    try {
      if (old == null) {
        await ItemService.instance.addItem(item);
      } else {
        await ItemService.instance.updateItem(item);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(old == null ? 'Barang ditambahkan.' : 'Barang diperbarui.'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Barang' : 'Tambah Barang')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama barang'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Nama barang wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [
                for (final category in _categoryOptions)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _totalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Total stok',
                helperText: _isEdit
                    ? 'Sedang dipinjam: ${widget.item!.borrowedCount} unit'
                    : null,
              ),
              validator: _validateTotal,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _condition,
              decoration: const InputDecoration(labelText: 'Kondisi'),
              items: [
                for (final condition in _conditionOptions)
                  DropdownMenuItem(value: condition, child: Text(condition)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _condition = value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL gambar (opsional)',
                hintText: 'https://...',
              ),
              validator: _validateImageUrl,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Barang'),
            ),
          ],
        ),
      ),
    );
  }
}
