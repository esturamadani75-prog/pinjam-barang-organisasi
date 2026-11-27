import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/borrowing.dart';

/// Pengajuan dan data peminjaman di koleksi `borrowings`.
class BorrowingService {
  BorrowingService._();

  static final BorrowingService instance = BorrowingService._();

  CollectionReference<Map<String, dynamic>> get _borrowings =>
      FirebaseFirestore.instance.collection('borrowings');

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

  List<Borrowing> _toList(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map((doc) => Borrowing.fromMap(doc.id, doc.data()))
        .toList();
  }
}
