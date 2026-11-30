import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/borrow_validator.dart';
import '../../core/utils/date_utils.dart';
import '../../models/borrowing.dart';
import '../../models/item.dart';
import '../../services/auth_service.dart';
import '../../services/borrowing_service.dart';
import '../../services/item_service.dart';

/// Form pengajuan peminjaman satu barang.
///
/// Pengajuan disimpan dengan status `pending`; stok baru berkurang setelah
/// admin menyetujui.
class BorrowFormScreen extends StatefulWidget {
  const BorrowFormScreen({super.key, required this.item});

  final Item item;

  @override
  State<BorrowFormScreen> createState() => _BorrowFormScreenState();
}

class _BorrowFormScreenState extends State<BorrowFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _purposeController = TextEditingController();
  late DateTime _borrowDate;
  late DateTime _dueDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _borrowDate = BorrowValidator.dateOnly(DateTime.now());
    _dueDate = _borrowDate.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _pickBorrowDate() async {
    final today = BorrowValidator.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _borrowDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked == null) return;
    setState(() {
      _borrowDate = picked;
      // Jaga agar tanggal kembali tetap di rentang yang diizinkan.
      final maxDue =
          picked.add(const Duration(days: BorrowValidator.maxBorrowDays));
      if (_dueDate.isBefore(picked) || _dueDate.isAfter(maxDue)) {
        _dueDate = picked.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: _borrowDate,
      lastDate:
          _borrowDate.add(const Duration(days: BorrowValidator.maxBorrowDays)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError = BorrowValidator.validateDates(_borrowDate, _dueDate);
    if (dateError != null) {
      _showMessage(dateError);
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage('Sesi berakhir, silakan masuk lagi.');
      return;
    }

    if (_submitting) return; // cegah pengajuan ganda
    setState(() => _submitting = true);
    try {
      final quantity = int.parse(_quantityController.text.trim());

      // Stok di halaman ini bisa sudah basi (misalnya anggota lain baru saja
      // disetujui), jadi cek ulang stok terbaru dari server sebelum kirim.
      final latest = await ItemService.instance.getItem(widget.item.id);
      if (latest == null) {
        throw const BorrowingException('Barang sudah dihapus dari inventaris.');
      }
      final stockError =
          BorrowValidator.validateQuantity(quantity, latest.availableStock);
      if (stockError != null) {
        throw BorrowingException('Stok baru saja berubah. $stockError');
      }

      final profile = await AuthService.instance.getProfile(user.uid);
      final borrowing = Borrowing(
        id: '',
        userId: user.uid,
        borrowerName: profile?.name ?? user.email ?? 'Anggota',
        itemId: widget.item.id,
        itemName: widget.item.name,
        quantity: quantity,
        borrowDate: _borrowDate,
        dueDate: _dueDate,
        purpose: _purposeController.text.trim(),
      );
      await BorrowingService.instance.createBorrowing(borrowing);
      if (!mounted) return;
      _showMessage('Pengajuan terkirim. Tunggu persetujuan admin.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        e is BorrowingException
            ? e.message
            : 'Gagal mengirim pengajuan: ${AuthService.errorMessage(e)}',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Form Peminjaman')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Stok tersedia ${item.availableStock} · ${item.condition}',
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah barang',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (value) => BorrowValidator.validateQuantity(
                int.tryParse(value?.trim() ?? ''),
                item.availableStock,
              ),
            ),
            const SizedBox(height: 16),
            _DateField(
              label: 'Tanggal pinjam',
              value: _borrowDate,
              onTap: _pickBorrowDate,
            ),
            const SizedBox(height: 16),
            _DateField(
              label: 'Tanggal kembali',
              value: _dueDate,
              onTap: _pickDueDate,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                'Lama pinjam maksimal ${BorrowValidator.maxBorrowDays} hari.',
                style: textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _purposeController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Keperluan',
                hintText: 'Contoh: Seminar himpunan di aula FKIP',
                alignLabelWithHint: true,
              ),
              validator: BorrowValidator.validatePurpose,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: const Text('Ajukan Peminjaman'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(AppDateUtils.formatDate(value)),
      ),
    );
  }
}
