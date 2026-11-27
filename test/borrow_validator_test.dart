import 'package:flutter_test/flutter_test.dart';
import 'package:orgloan/core/utils/borrow_validator.dart';

void main() {
  group('validateQuantity', () {
    test('jumlah kosong ditolak', () {
      expect(BorrowValidator.validateQuantity(null, 3), isNotNull);
    });

    test('jumlah 0 ditolak', () {
      expect(BorrowValidator.validateQuantity(0, 3), isNotNull);
    });

    test('jumlah melebihi stok ditolak', () {
      expect(BorrowValidator.validateQuantity(4, 3), isNotNull);
    });

    test('jumlah sama dengan stok diterima', () {
      expect(BorrowValidator.validateQuantity(3, 3), isNull);
    });
  });

  group('validateDates', () {
    final today = DateTime(2026, 11, 26, 10, 30);

    test('tanggal kosong ditolak', () {
      expect(BorrowValidator.validateDates(null, today, today: today),
          isNotNull);
    });

    test('tanggal pinjam sebelum hari ini ditolak', () {
      expect(
        BorrowValidator.validateDates(
          DateTime(2026, 11, 25),
          DateTime(2026, 11, 27),
          today: today,
        ),
        isNotNull,
      );
    });

    test('tanggal kembali sebelum tanggal pinjam ditolak', () {
      expect(
        BorrowValidator.validateDates(
          DateTime(2026, 11, 28),
          DateTime(2026, 11, 27),
          today: today,
        ),
        isNotNull,
      );
    });

    test('lama pinjam lebih dari 7 hari ditolak', () {
      expect(
        BorrowValidator.validateDates(
          DateTime(2026, 11, 26),
          DateTime(2026, 12, 4),
          today: today,
        ),
        isNotNull,
      );
    });

    test('pinjam hari ini, kembali 7 hari lagi diterima', () {
      expect(
        BorrowValidator.validateDates(
          DateTime(2026, 11, 26),
          DateTime(2026, 12, 3),
          today: today,
        ),
        isNull,
      );
    });
  });

  group('validatePurpose', () {
    test('keperluan kosong ditolak', () {
      expect(BorrowValidator.validatePurpose('   '), isNotNull);
    });

    test('keperluan terisi diterima', () {
      expect(BorrowValidator.validatePurpose('Seminar himpunan'), isNull);
    });
  });
}
