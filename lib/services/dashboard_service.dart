import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/borrowing.dart';
import '../models/item.dart';

/// Ringkasan inventaris untuk dashboard admin.
class ItemSummary {
  const ItemSummary({
    required this.itemTypes,
    required this.totalStock,
    required this.availableStock,
  });

  final int itemTypes;
  final int totalStock;
  final int availableStock;
}

/// Ringkasan aktivitas peminjaman untuk dashboard admin.
class BorrowingSummary {
  const BorrowingSummary({
    required this.pending,
    required this.active,
    required this.overdue,
    required this.returnRequested,
    required this.latestPending,
  });

  /// Pengajuan yang menunggu persetujuan.
  final int pending;

  /// Peminjaman yang sudah disetujui dan barangnya belum kembali.
  final int active;

  /// Bagian dari [active] yang sudah lewat batas pengembalian.
  final int overdue;

  /// Bagian dari [active] yang barangnya sudah diserahkan anggota dan
  /// menunggu konfirmasi admin.
  final int returnRequested;

  /// Paling banyak 5 pengajuan menunggu, terbaru di atas.
  final List<Borrowing> latestPending;
}

/// Menghitung angka dashboard dari koleksi `items` dan `borrowings`.
/// Hanya admin yang boleh membaca seluruh `borrowings` (firestore.rules).
class DashboardService {
  DashboardService._();

  static final DashboardService instance = DashboardService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<ItemSummary> itemSummary() {
    return _db.collection('items').snapshots().map((snapshot) {
      var total = 0;
      var available = 0;
      for (final doc in snapshot.docs) {
        final item = Item.fromMap(doc.id, doc.data());
        total += item.totalStock;
        available += item.availableStock;
      }
      return ItemSummary(
        itemTypes: snapshot.docs.length,
        totalStock: total,
        availableStock: available,
      );
    });
  }

  Stream<BorrowingSummary> borrowingSummary() {
    return _db.collection('borrowings').snapshots().map((snapshot) {
      final all = snapshot.docs
          .map((doc) => Borrowing.fromMap(doc.id, doc.data()))
          .toList();

      final pending =
          all.where((b) => b.status == BorrowStatus.pending).toList()
            ..sort((a, b) => _createdAt(b).compareTo(_createdAt(a)));
      final active = all
          .where((b) => b.status == BorrowStatus.approved)
          .toList();

      return BorrowingSummary(
        pending: pending.length,
        active: active.length,
        overdue: active.where((b) => b.isOverdue).length,
        returnRequested: active.where((b) => b.isReturnRequested).length,
        latestPending: pending.take(5).toList(),
      );
    });
  }

  static DateTime _createdAt(Borrowing b) => b.createdAt ?? b.borrowDate;
}
