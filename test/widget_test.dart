import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orgloan/screens/common/placeholder_screen.dart';

void main() {
  testWidgets('PlaceholderScreen menampilkan judul dan pemilik halaman',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PlaceholderScreen(title: 'Beranda', owner: 'Estu'),
      ),
    );

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Segera hadir — dikerjakan Estu'), findsOneWidget);
    expect(find.byIcon(Icons.construction), findsOneWidget);
  });
}
