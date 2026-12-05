import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/borrowing.dart';
import '../../services/auth_service.dart';
import '../../services/borrowing_service.dart';

/// Panel admin untuk memproses pengajuan dan pengembalian.
///
/// Tab Menunggu: setujui atau tolak. Tab Dipinjam: konfirmasi kembali;
/// barang yang sudah diserahkan anggota tampil paling atas.
/// Tab Riwayat: pengajuan yang ditolak dan barang yang sudah kembali.
class ManageBorrowingsScreen extends StatefulWidget {
  const ManageBorrowingsScreen({super.key});

  @override
  State<ManageBorrowingsScreen> createState() => _ManageBorrowingsScreenState();
}

class _ManageBorrowingsScreenState extends State<ManageBorrowingsScreen> {
  final _service = BorrowingService.instance;
  late final Stream<List<Borrowing>> _pending = _service.streamByStatus(
    BorrowStatus.pending,
  );
  late final Stream<List<Borrowing>> _approved = _service.streamByStatus(
    BorrowStatus.approved,
  );
  late final Stream<List<Borrowing>> _all = _service.streamAll();

  /// ID pengajuan yang sedang diproses, supaya tombolnya tidak ditekan dua kali.
  final Set<String> _busy = {};

  String get _adminId => AuthService.instance.currentUser?.uid ?? '';

  Future<void> _run(
    Borrowing borrowing,
    Future<void> Function() action,
    String successMessage,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy.add(borrowing.id));
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(AuthService.errorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _busy.remove(borrowing.id));
    }
  }

  Future<void> _approve(Borrowing b) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(
        title: 'Setujui pengajuan?',
        message:
            '${b.borrowerName} meminjam ${b.quantity} ${b.itemName}. '
            'Stok akan berkurang ${b.quantity}.',
        hint: 'Catatan (opsional), misalnya lokasi pengambilan',
        confirmLabel: 'Setujui',
        noteRequired: false,
      ),
    );
    if (note == null || !mounted) return;
    await _run(
      b,
      () => _service.approve(borrowingId: b.id, adminId: _adminId, note: note),
      'Pengajuan ${b.borrowerName} disetujui.',
    );
  }

  Future<void> _reject(Borrowing b) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(
        title: 'Tolak pengajuan?',
        message: '${b.borrowerName} · ${b.itemName} (${b.quantity} unit)',
        hint: 'Alasan penolakan',
        confirmLabel: 'Tolak',
        noteRequired: true,
      ),
    );
    if (note == null || !mounted) return;
    await _run(
      b,
      () => _service.reject(borrowingId: b.id, adminId: _adminId, note: note),
      'Pengajuan ${b.borrowerName} ditolak.',
    );
  }

  Future<void> _confirmReturn(Borrowing b) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi pengembalian?'),
        content: Text(
          '${b.itemName} (${b.quantity} unit) dari ${b.borrowerName} sudah '
          'diterima kembali. Stok akan bertambah ${b.quantity}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sudah kembali'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(
      b,
      () => _service.confirmReturn(borrowingId: b.id, adminId: _adminId),
      '${b.itemName} sudah dikembalikan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Peminjaman'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Menunggu'),
              Tab(text: 'Dipinjam'),
              Tab(text: 'Riwayat'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _BorrowingTab(
              stream: _pending,
              emptyMessage: 'Tidak ada pengajuan yang menunggu.',
              cardBuilder: (b) => _BorrowingCard(
                borrowing: b,
                busy: _busy.contains(b.id),
                actions: [
                  OutlinedButton(
                    onPressed: () => _reject(b),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.danger,
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text('Tolak'),
                  ),
                  FilledButton(
                    onPressed: () => _approve(b),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text('Setujui'),
                  ),
                ],
              ),
            ),
            _BorrowingTab(
              stream: _approved,
              // Yang sudah diserahkan anggota diperiksa lebih dulu.
              sort: (a, b) => (b.isReturnRequested ? 1 : 0).compareTo(
                a.isReturnRequested ? 1 : 0,
              ),
              emptyMessage: 'Tidak ada barang yang sedang dipinjam.',
              cardBuilder: (b) => _BorrowingCard(
                borrowing: b,
                busy: _busy.contains(b.id),
                actions: [
                  FilledButton.icon(
                    onPressed: () => _confirmReturn(b),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    icon: const Icon(Icons.assignment_return_outlined),
                    label: const Text('Konfirmasi Kembali'),
                  ),
                ],
              ),
            ),
            _BorrowingTab(
              stream: _all,
              filter: (b) => !b.isActive,
              emptyMessage: 'Riwayat masih kosong.',
              cardBuilder: (b) => _BorrowingCard(borrowing: b),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorrowingTab extends StatelessWidget {
  const _BorrowingTab({
    required this.stream,
    required this.emptyMessage,
    required this.cardBuilder,
    this.filter,
    this.sort,
  });

  final Stream<List<Borrowing>> stream;
  final String emptyMessage;
  final Widget Function(Borrowing borrowing) cardBuilder;
  final bool Function(Borrowing borrowing)? filter;
  final int Function(Borrowing a, Borrowing b)? sort;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Borrowing>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return EmptyState(
            icon: Icons.error_outline,
            message: 'Gagal memuat data.\n${snapshot.error}',
          );
        }
        if (!snapshot.hasData) return const LoadingView();

        final list = filter == null
            ? List.of(snapshot.data!)
            : snapshot.data!.where(filter!).toList();
        if (sort != null) list.sort(sort);
        if (list.isEmpty) return EmptyState(message: emptyMessage);

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => cardBuilder(list[index]),
        );
      },
    );
  }
}

class _BorrowingCard extends StatelessWidget {
  const _BorrowingCard({
    required this.borrowing,
    this.actions = const [],
    this.busy = false,
  });

  final Borrowing borrowing;
  final List<Widget> actions;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final b = borrowing;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(
          color: b.isReturnRequested
              ? colors.primary
              : b.isOverdue
              ? AppTheme.danger
              : colors.outlineVariant,
          width: b.isReturnRequested ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  b.borrowerName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              StatusBadge(status: b.status),
            ],
          ),
          const SizedBox(height: 4),
          Text('${b.itemName} · ${b.quantity} unit'),
          Text(
            AppDateUtils.formatRange(b.borrowDate, b.dueDate),
            style: textTheme.bodySmall,
          ),
          if (b.purpose.isNotEmpty)
            Text('Keperluan: ${b.purpose}', style: textTheme.bodySmall),
          if (b.isOverdue)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Terlambat dikembalikan',
                style: TextStyle(
                  color: AppTheme.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (b.isReturnRequested)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Sudah diserahkan anggota '
                '${AppDateUtils.formatDate(b.returnRequestedAt!)} — '
                'cek barangnya lalu konfirmasi',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (b.returnDate != null)
            Text(
              'Dikembalikan ${AppDateUtils.formatDate(b.returnDate!)}',
              style: textTheme.bodySmall,
            ),
          if (b.adminNote.isNotEmpty)
            Text('Catatan: ${b.adminNote}', style: textTheme.bodySmall),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (busy)
              const LinearProgressIndicator()
            else
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: actions,
              ),
          ],
        ],
      ),
    );
  }
}

/// Dialog berisi kolom catatan. Mengembalikan teks catatan, atau null bila
/// dibatalkan. Controller ada di State dialog supaya dibuang dengan benar.
class _NoteDialog extends StatefulWidget {
  const _NoteDialog({
    required this.title,
    required this.message,
    required this.hint,
    required this.confirmLabel,
    required this.noteRequired,
  });

  final String title;
  final String message;
  final String hint;
  final String confirmLabel;
  final bool noteRequired;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final text = _controller.text.trim();
    if (widget.noteRequired && text.isEmpty) {
      setState(() => _error = 'Catatan wajib diisi');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLines: 2,
            autofocus: widget.noteRequired,
            decoration: InputDecoration(
              hintText: widget.hint,
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _confirm, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
