import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orgloan/core/widgets/empty_state.dart';
import 'package:orgloan/core/widgets/item_card.dart';
import 'package:orgloan/core/widgets/status_badge.dart';
import 'package:orgloan/models/borrowing.dart';
import 'package:orgloan/models/item.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

Item _item({int available = 1}) => Item(
      id: 'i1',
      name: 'Proyektor Epson',
      category: 'Elektronik',
      description: '',
      totalStock: 2,
      availableStock: available,
      condition: 'Baik',
    );

void main() {
  testWidgets('StatusBadge menampilkan label untuk setiap status',
      (tester) async {
    for (final status in BorrowStatus.values) {
      await tester.pumpWidget(_wrap(StatusBadge(status: status)));
      expect(find.text(status.label), findsOneWidget);
    }
  });

  testWidgets('ItemCard menampilkan nama, kategori, kondisi, dan stok',
      (tester) async {
    await tester.pumpWidget(_wrap(ItemCard(item: _item())));

    expect(find.text('Proyektor Epson'), findsOneWidget);
    expect(find.text('Elektronik'), findsOneWidget);
    expect(find.text('Baik'), findsOneWidget);
    expect(find.text('Tersedia 1 dari 2'), findsOneWidget);
  });

  testWidgets('ItemCard menampilkan "Stok habis" bila stok 0',
      (tester) async {
    await tester.pumpWidget(_wrap(ItemCard(item: _item(available: 0))));

    expect(find.text('Stok habis'), findsOneWidget);
  });

  testWidgets('ItemCard memanggil onTap saat diketuk', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(ItemCard(item: _item(), onTap: () => tapped = true)),
    );

    await tester.tap(find.byType(ItemCard));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('EmptyState menampilkan pesan dan tombol aksi', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          message: 'Barang tidak ditemukan.',
          actionLabel: 'Reset filter',
          onAction: () => pressed = true,
        ),
      ),
    );

    expect(find.text('Barang tidak ditemukan.'), findsOneWidget);
    await tester.tap(find.text('Reset filter'));
    expect(pressed, isTrue);
  });
}
