/// Aturan validasi form peminjaman.
///
/// Dibuat sebagai fungsi murni (tanpa Flutter dan Firebase) supaya mudah
/// diuji dengan unit test di test/borrow_validator_test.dart.
class BorrowValidator {
  BorrowValidator._();

  /// Lama pinjam paling lama, dihitung dari tanggal pinjam ke tanggal kembali.
  static const int maxBorrowDays = 7;

  static String? validateQuantity(int? quantity, int available) {
    if (quantity == null) return 'Jumlah wajib diisi angka';
    if (quantity < 1) return 'Jumlah minimal 1';
    if (quantity > available) {
      return 'Jumlah melebihi stok tersedia ($available)';
    }
    return null;
  }

  /// [today] bisa diisi saat pengujian; kosong berarti hari ini.
  static String? validateDates(
    DateTime? borrowDate,
    DateTime? dueDate, {
    DateTime? today,
  }) {
    if (borrowDate == null || dueDate == null) {
      return 'Tanggal pinjam dan tanggal kembali wajib diisi';
    }
    final now = today ?? DateTime.now();
    final start = dateOnly(borrowDate);
    final end = dateOnly(dueDate);

    if (start.isBefore(dateOnly(now))) {
      return 'Tanggal pinjam tidak boleh sebelum hari ini';
    }
    if (end.isBefore(start)) {
      return 'Tanggal kembali tidak boleh sebelum tanggal pinjam';
    }
    if (end.difference(start).inDays > maxBorrowDays) {
      return 'Lama pinjam maksimal $maxBorrowDays hari';
    }
    return null;
  }

  static String? validatePurpose(String? purpose) {
    if (purpose == null || purpose.trim().isEmpty) {
      return 'Keperluan wajib diisi';
    }
    return null;
  }

  /// Membuang jam dan menit supaya yang dibandingkan hanya tanggalnya.
  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
