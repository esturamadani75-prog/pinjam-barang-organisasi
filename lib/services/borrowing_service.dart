import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/borrowing.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class BorrowingException implements Exception {
  const BorrowingException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Pengajuan, persetujuan, penolakan, dan pengembalian di koleksi
/// `borrowings`.
class BorrowingService {
  BorrowingService._();

  static final BorrowingService instance = BorrowingService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _borrowings =>
      _db.collection('borrowings');

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection('items');

  /// Menyimpan pengajuan baru berstatus `pending`.
  /// Stok barang belum berubah sampai admin menyetujui.
  Future<void> createBorrowing(Borrowing borrowing) =>
      _borrowings.add(borrowing.toMap());

  /// Peminjaman milik satu anggota, terbaru di atas.
  ///
  /// Filter `user_id` wajib ada: firestore.rules hanya mengizinkan anggota
  /// membaca dokumen miliknya sendiri. Butuh indeks (user_id, created_at).
  Stream<List<Borrowing>> streamMyBorrowings(String uid) {
    return _borrowings
        .where('user_id', isEqualTo: uid)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(_toList);
  }

  /// Peminjaman dengan satu status, untuk panel admin.
  /// Butuh indeks (status, created_at).
  Stream<List<Borrowing>> streamByStatus(BorrowStatus status) {
    return _borrowings
        .where('status', isEqualTo: status.name)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(_toList);
  }

  /// Semua peminjaman, untuk riwayat di panel admin.
  Stream<List<Borrowing>> streamAll() {
    return _borrowings
        .orderBy('created_at', descending: true)
        .snapshots()
        .map(_toList);
  }

  /// Menyetujui pengajuan dan mengurangi stok dalam satu transaksi.
  ///
  /// Transaksi membaca ulang status dan stok terbaru di server, jadi dua
  /// admin yang menyetujui bersamaan tidak bisa membuat stok minus.
  Future<void> approve({
    required String borrowingId,
    required String adminId,
    String note = '',
  }) {
    return _db.runTransaction((tx) async {
      final borrowingRef = _borrowings.doc(borrowingId);
      final borrowing = await _readBorrowing(tx, borrowingRef);
      if (borrowing.status != BorrowStatus.pending) {
        throw const BorrowingException('Pengajuan ini sudah diproses.');
      }

      final itemRef = _items.doc(borrowing.itemId);
      final itemSnap = await tx.get(itemRef);
      final itemData = itemSnap.data();
      if (itemData == null) {
        throw const BorrowingException('Barang sudah dihapus dari inventaris.');
      }
      final available = _toInt(itemData['available_stock']);
      if (available < borrowing.quantity) {
        throw BorrowingException(
          'Stok tidak cukup: tersedia $available, diminta ${borrowing.quantity}.',
        );
      }

      tx.update(itemRef, {'available_stock': available - borrowing.quantity});
      tx.update(borrowingRef, {
        'status': BorrowStatus.approved.name,
        'admin_id': adminId,
        'admin_note': note.trim(),
      });
    });
  }

  /// Menolak pengajuan. Catatan wajib supaya anggota tahu alasannya.
  Future<void> reject({
    required String borrowingId,
    required String adminId,
    required String note,
  }) {
    if (note.trim().isEmpty) {
      return Future.error(
        const BorrowingException('Catatan penolakan wajib diisi.'),
      );
    }
    return _db.runTransaction((tx) async {
      final borrowingRef = _borrowings.doc(borrowingId);
      final borrowing = await _readBorrowing(tx, borrowingRef);
      if (borrowing.status != BorrowStatus.pending) {
        throw const BorrowingException('Pengajuan ini sudah diproses.');
      }
      tx.update(borrowingRef, {
        'status': BorrowStatus.rejected.name,
        'admin_id': adminId,
        'admin_note': note.trim(),
      });
    });
  }

  /// Anggota menandai barang sudah diserahkan kembali ke pengurus.
  ///
  /// Status tetap `approved` dan stok belum berubah; stok baru bertambah
  /// setelah admin memanggil [confirmReturn]. firestore.rules hanya
  /// mengizinkan anggota mengisi field `return_requested_at` pada
  /// peminjaman miliknya yang sedang berjalan.
  Future<void> requestReturn(Borrowing borrowing) async {
    if (borrowing.status != BorrowStatus.approved) {
      throw const BorrowingException(
        'Hanya barang yang sedang dipinjam yang bisa dikembalikan.',
      );
    }
    if (borrowing.returnRequestedAt != null) {
      throw const BorrowingException(
        'Pengembalian sudah diajukan, tunggu konfirmasi admin.',
      );
    }
    await _borrowings.doc(borrowing.id).update({
      'return_requested_at': FieldValue.serverTimestamp(),
    });
  }

  /// Mengonfirmasi barang sudah kembali dan menambah stok lagi.
  Future<void> confirmReturn({
    required String borrowingId,
    required String adminId,
  }) {
    return _db.runTransaction((tx) async {
      final borrowingRef = _borrowings.doc(borrowingId);
      final borrowing = await _readBorrowing(tx, borrowingRef);
      if (borrowing.status != BorrowStatus.approved) {
        throw const BorrowingException(
          'Hanya peminjaman yang sedang berjalan yang bisa dikembalikan.',
        );
      }

      final itemRef = _items.doc(borrowing.itemId);
      final itemData = (await tx.get(itemRef)).data();
      if (itemData != null) {
        final available = _toInt(itemData['available_stock']);
        final total = _toInt(itemData['total_stock']);
        tx.update(itemRef, {
          // Tidak boleh melebihi total stok.
          'available_stock': math.min(available + borrowing.quantity, total),
        });
      }

      tx.update(borrowingRef, {
        'status': BorrowStatus.returned.name,
        'admin_id': adminId,
        'return_date': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<Borrowing> _readBorrowing(
    Transaction tx,
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    final snap = await tx.get(ref);
    final data = snap.data();
    if (data == null) {
      throw const BorrowingException('Pengajuan tidak ditemukan.');
    }
    return Borrowing.fromMap(snap.id, data);
  }

  static int _toInt(dynamic value) => value is num ? value.toInt() : 0;

  List<Borrowing> _toList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => Borrowing.fromMap(doc.id, doc.data()))
        .toList();
  }
}
