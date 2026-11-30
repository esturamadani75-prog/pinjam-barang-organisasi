import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/widgets/item_image.dart';
import '../../models/item.dart';
import '../../services/item_service.dart';

/// Batas ukuran gambar setelah dikompres. Dokumen Firestore maksimal 1 MB,
/// dan base64 menambah ukuran sekitar sepertiga.
const int _maxImageBytes = 600 * 1024;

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
  late String _category;
  late String _condition;
  bool _saving = false;
  bool _pickingImage = false;

  /// Isi field `image_url`: data URI hasil pilih file, URL lama, atau kosong.
  late String _imageSource;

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
    _imageSource = item?.imageUrl ?? '';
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

  Future<void> _pickImage() async {
    setState(() => _pickingImage = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 70,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length > _maxImageBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gambar terlalu besar. Pilih gambar di bawah 600 KB.'),
          ),
        );
        return;
      }
      final mime = picked.mimeType ?? 'image/jpeg';
      setState(() => _imageSource = 'data:$mime;base64,${base64Encode(bytes)}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Widget _imagePicker() {
    final colors = Theme.of(context).colorScheme;
    final provider = itemImageProvider(_imageSource);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gambar barang (opsional)',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 96,
                height: 96,
                color: colors.primary.withValues(alpha: 0.08),
                child: provider == null
                    ? Icon(categoryIcon(_category),
                        size: 40, color: colors.primary)
                    : Image(
                        image: provider,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.broken_image_outlined,
                          color: colors.error,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickingImage || _saving ? null : _pickImage,
                    icon: _pickingImage
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_library_outlined),
                    label: Text(provider == null ? 'Pilih gambar' : 'Ganti gambar'),
                  ),
                  if (provider != null)
                    TextButton.icon(
                      onPressed: _saving
                          ? null
                          : () => setState(() => _imageSource = ''),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus gambar'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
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
      imageUrl: _imageSource,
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
            _imagePicker(),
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
