import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../common/placeholder_screen.dart';

class BorrowFormScreen extends StatelessWidget {
  const BorrowFormScreen({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Form Peminjaman', owner: 'Hammam');
}
