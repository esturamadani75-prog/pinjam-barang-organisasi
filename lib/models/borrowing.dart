import 'package:cloud_firestore/cloud_firestore.dart';

/// Status peminjaman pada koleksi `borrowings`.
enum BorrowStatus { pending, approved, rejected, returned }

extension BorrowStatusLabel on BorrowStatus {
  /// Label berbahasa Indonesia untuk ditampilkan di aplikasi.
  String get label => switch (this) {
        BorrowStatus.pending => 'Menunggu',
        BorrowStatus.approved => 'Disetujui',
        BorrowStatus.rejected => 'Ditolak',
        BorrowStatus.returned => 'Dikembalikan',
      };
}

/// Model koleksi `borrowings` (transaksi peminjaman dan pengembalian).
class Borrowing {
  const Borrowing({
    required this.id,
    required this.userId,
    required this.borrowerName,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    this.returnRequestedAt,
    this.status = BorrowStatus.pending,
    this.adminNote = '',
    this.adminId = '',
    this.purpose = '',
    this.createdAt,
  });

  final String id;
  final String userId;
  final String borrowerName;
  final String itemId;
  final String itemName;
  final int quantity;
  final DateTime borrowDate;
  final DateTime dueDate;
  final DateTime? returnDate;

  /// Waktu anggota menekan "Kembalikan Barang". Status tetap `approved`
  /// sampai admin mengonfirmasi barang benar-benar sudah diterima.
  final DateTime? returnRequestedAt;
  final BorrowStatus status;
  final String adminNote;
  final String adminId;
  final String purpose;
  final DateTime? createdAt;

  /// Masih dipinjam dan sudah lewat dari hari batas pengembalian.
  bool get isOverdue {
    if (status != BorrowStatus.approved) return false;
    // Barang sudah diserahkan anggota, tinggal menunggu konfirmasi admin.
    if (returnRequestedAt != null) return false;
    final endOfDueDay = DateTime(dueDate.year, dueDate.month, dueDate.day + 1);
    return DateTime.now().isAfter(endOfDueDay);
  }

  /// Anggota sudah mengembalikan barang dan menunggu konfirmasi admin.
  bool get isReturnRequested =>
      status == BorrowStatus.approved && returnRequestedAt != null;

  /// Belum selesai: masih menunggu atau sedang dipinjam.
  bool get isActive =>
      status == BorrowStatus.pending || status == BorrowStatus.approved;

  static DateTime? _toDate(dynamic value) =>
      value is Timestamp ? value.toDate() : null;

  static BorrowStatus parseStatus(dynamic value) => BorrowStatus.values
      .firstWhere((s) => s.name == value, orElse: () => BorrowStatus.pending);

  factory Borrowing.fromMap(String id, Map<String, dynamic> map) {
    final created = _toDate(map['created_at']);
    return Borrowing(
      id: id,
      userId: map['user_id']?.toString() ?? '',
      borrowerName: map['borrower_name']?.toString() ?? '',
      itemId: map['item_id']?.toString() ?? '',
      itemName: map['item_name']?.toString() ?? '',
      quantity: map['quantity'] is num ? (map['quantity'] as num).toInt() : 1,
      borrowDate: _toDate(map['borrow_date']) ?? created ?? DateTime.now(),
      dueDate: _toDate(map['due_date']) ?? created ?? DateTime.now(),
      returnDate: _toDate(map['return_date']),
      returnRequestedAt: _toDate(map['return_requested_at']),
      status: parseStatus(map['status']),
      adminNote: map['admin_note']?.toString() ?? '',
      adminId: map['admin_id']?.toString() ?? '',
      purpose: map['purpose']?.toString() ?? '',
      createdAt: created,
    );
  }

  /// Data untuk pengajuan baru. Perubahan status sesudahnya memakai
  /// `update` dengan field yang berubah saja, supaya `created_at` tetap.
  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'borrower_name': borrowerName,
        'item_id': itemId,
        'item_name': itemName,
        'quantity': quantity,
        'borrow_date': Timestamp.fromDate(borrowDate),
        'due_date': Timestamp.fromDate(dueDate),
        'return_date':
            returnDate != null ? Timestamp.fromDate(returnDate!) : null,
        'return_requested_at': null,
        'status': status.name,
        'admin_note': adminNote,
        'admin_id': adminId,
        'purpose': purpose,
        'created_at': FieldValue.serverTimestamp(),
      };
}
