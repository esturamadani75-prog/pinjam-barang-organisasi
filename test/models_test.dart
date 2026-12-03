import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orgloan/models/app_user.dart';
import 'package:orgloan/models/borrowing.dart';
import 'package:orgloan/models/item.dart';

void main() {
  group('Item.fromMap', () {
    test('membaca angka bertipe int', () {
      final item = Item.fromMap('i1', <String, dynamic>{
        'name': 'Proyektor Epson',
        'category': 'Elektronik',
        'total_stock': 2,
        'available_stock': 1,
        'condition': 'Baik',
      });

      expect(item.id, 'i1');
      expect(item.totalStock, 2);
      expect(item.availableStock, 1);
      expect(item.borrowedCount, 1);
      expect(item.isAvailable, isTrue);
    });

    test('membaca angka bertipe double dari Console', () {
      final item = Item.fromMap('i2', <String, dynamic>{
        'name': 'Kamera DSLR',
        'total_stock': 1.0,
        'available_stock': 0.0,
      });

      expect(item.totalStock, 1);
      expect(item.availableStock, 0);
      expect(item.isAvailable, isFalse);
    });

    test('field yang tidak ada diberi nilai bawaan', () {
      final item = Item.fromMap('i3', <String, dynamic>{});

      expect(item.name, '');
      expect(item.imageUrl, '');
      expect(item.totalStock, 0);
      expect(item.createdAt, isNull);
    });
  });

  test('Item.toMap memakai nama field Firestore', () {
    final item = Item(
      id: 'i1',
      name: 'Speaker Aktif',
      category: 'Audio',
      description: 'Speaker 15 inci',
      totalStock: 2,
      availableStock: 2,
      condition: 'Baik',
      createdAt: DateTime(2026, 11, 24),
    );

    final map = item.toMap();
    expect(
      map.keys,
      containsAll(<String>[
        'name',
        'category',
        'description',
        'total_stock',
        'available_stock',
        'condition',
        'image_url',
        'created_at',
      ]),
    );
    expect(map['created_at'], isA<Timestamp>());
    expect(item.toUpdateMap().containsKey('created_at'), isFalse);
  });

  group('Borrowing.fromMap', () {
    final base = <String, dynamic>{
      'user_id': 'u1',
      'borrower_name': 'Estu',
      'item_id': 'i1',
      'item_name': 'Proyektor Epson',
      'quantity': 2,
      'purpose': 'Seminar himpunan',
      'borrow_date': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'due_date': Timestamp.fromDate(DateTime(2026, 12, 3)),
      'status': 'approved',
    };

    test('membaca status, jumlah, dan tanggal', () {
      final b = Borrowing.fromMap('b1', base);

      expect(b.status, BorrowStatus.approved);
      expect(b.quantity, 2);
      expect(b.borrowDate, DateTime(2026, 12, 1));
      expect(b.dueDate, DateTime(2026, 12, 3));
      expect(b.returnDate, isNull);
      expect(b.isActive, isTrue);
    });

    test('status yang tidak dikenal dibaca sebagai pending', () {
      final b = Borrowing.fromMap('b2', {...base, 'status': 'tidak-ada'});
      expect(b.status, BorrowStatus.pending);
    });

    test('pengembalian yang diajukan anggota menunggu konfirmasi admin', () {
      final past = Timestamp.fromDate(DateTime(2020, 1, 1));
      final requested = Borrowing.fromMap('b6', {
        ...base,
        'due_date': past,
        'return_requested_at': Timestamp.fromDate(DateTime(2020, 1, 2)),
      });

      expect(requested.isReturnRequested, isTrue);
      expect(requested.isActive, isTrue);
      expect(requested.isOverdue, isFalse);
      expect(Borrowing.fromMap('b7', base).isReturnRequested, isFalse);
    });

    test('terlambat hanya bila disetujui dan lewat batas kembali', () {
      final past = Timestamp.fromDate(DateTime(2020, 1, 1));
      final future = Timestamp.fromDate(DateTime(2100, 1, 1));

      expect(
        Borrowing.fromMap('b3', {...base, 'due_date': past}).isOverdue,
        isTrue,
      );
      expect(
        Borrowing.fromMap('b4', {...base, 'due_date': future}).isOverdue,
        isFalse,
      );
      expect(
        Borrowing.fromMap(
          'b5',
          {...base, 'due_date': past, 'status': 'returned'},
        ).isOverdue,
        isFalse,
      );
    });
  });

  test('label status berbahasa Indonesia', () {
    expect(
      BorrowStatus.values.map((s) => s.label).toList(),
      ['Menunggu', 'Disetujui', 'Ditolak', 'Dikembalikan'],
    );
  });

  test('AppUser membedakan admin dan anggota', () {
    final admin = AppUser.fromMap('a1', <String, dynamic>{'role': 'admin'});
    final member = AppUser.fromMap('m1', <String, dynamic>{});

    expect(admin.isAdmin, isTrue);
    expect(member.isAdmin, isFalse);
    expect(member.role, AppUser.roleMember);
  });
}
