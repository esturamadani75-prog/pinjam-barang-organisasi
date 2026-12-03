import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/borrowing.dart';
import '../../services/auth_service.dart';
import '../../services/borrowing_service.dart';

/// Status dan riwayat peminjaman milik anggota yang sedang masuk.
///
/// Tab Aktif: menunggu dan sedang dipinjam; barang yang dipinjam bisa
/// ditandai sudah dikembalikan lalu menunggu konfirmasi admin.
/// Tab Riwayat: ditolak dan sudah dikembalikan.
class MyBorrowingsScreen extends StatefulWidget {
  const MyBorrowingsScreen({super.key});

  @override
  State<MyBorrowingsScreen> createState() => _MyBorrowingsScreenState();
}

class _MyBorrowingsScreenState extends State<MyBorrowingsScreen> {
  Stream<List<Borrowing>>? _borrowings;

  @override
  void initState() {
    super.initState();
    final uid = AuthService.instance.currentUser?.uid;
    if (uid != null) {
      _borrowings = BorrowingService.instance.streamMyBorrowings(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Riwayat Peminjaman'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Aktif'), Tab(text: 'Riwayat')],
          ),
        ),
        body: StreamBuilder<List<Borrowing>>(
          stream: _borrowings,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return EmptyState(
                icon: Icons.error_outline,
                message: 'Gagal memuat peminjaman.\n${snapshot.error}',
              );
            }
            if (!snapshot.hasData) return const LoadingView();

            final all = snapshot.data!;
            final active = all.where((b) => b.isActive).toList();
            final history = all.where((b) => !b.isActive).toList();

            return TabBarView(
              children: [
                _BorrowingList(
                  borrowings: active,
                  emptyMessage:
                      'Belum ada peminjaman aktif.\nAjukan dari menu Barang.',
                ),
                _BorrowingList(
                  borrowings: history,
                  emptyMessage: 'Riwayat peminjaman masih kosong.',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BorrowingList extends StatelessWidget {
  const _BorrowingList({required this.borrowings, required this.emptyMessage});

  final List<Borrowing> borrowings;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (borrowings.isEmpty) return EmptyState(message: emptyMessage);
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: borrowings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          _BorrowingCard(borrowing: borrowings[index]),
    );
  }
}

class _BorrowingCard extends StatefulWidget {
  const _BorrowingCard({required this.borrowing});

  final Borrowing borrowing;

  @override
  State<_BorrowingCard> createState() => _BorrowingCardState();
}

class _BorrowingCardState extends State<_BorrowingCard> {
  bool _sending = false;

  Future<void> _requestReturn() async {
    final b = widget.borrowing;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kembalikan barang?'),
        content: Text(
          'Serahkan ${b.itemName} (${b.quantity} unit) ke pengurus, lalu tekan '
          'Sudah Diserahkan. Peminjaman selesai setelah admin mengecek dan '
          'mengonfirmasi barangnya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sudah Diserahkan'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await BorrowingService.instance.requestReturn(b);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Pengembalian dicatat. Menunggu konfirmasi admin.'),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(AuthService.errorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.borrowing;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  b.itemName,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              StatusBadge(status: b.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${b.quantity} unit · '
            '${AppDateUtils.formatRange(b.borrowDate, b.dueDate)}',
            style: textTheme.bodySmall,
          ),
          if (b.purpose.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Keperluan: ${b.purpose}', style: textTheme.bodySmall),
          ],
          if (b.isOverdue) ...[
            const SizedBox(height: 8),
            const Text(
              'Terlambat — segera kembalikan ke pengurus',
              style: TextStyle(
                color: AppTheme.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (b.isReturnRequested) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Sudah diserahkan ${AppDateUtils.formatDate(b.returnRequestedAt!)}'
                ' · menunggu konfirmasi admin',
                style: textTheme.bodySmall?.copyWith(color: colors.primary),
              ),
            ),
          ],
          if (b.returnDate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Dikembalikan ${AppDateUtils.formatDate(b.returnDate!)}',
              style: textTheme.bodySmall,
            ),
          ],
          if (b.adminNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Catatan admin: ${b.adminNote}',
                  style: textTheme.bodySmall),
            ),
          ],
          if (b.status == BorrowStatus.approved && !b.isReturnRequested) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: _sending
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : FilledButton.icon(
                      onPressed: _requestReturn,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: const Text('Kembalikan Barang'),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
