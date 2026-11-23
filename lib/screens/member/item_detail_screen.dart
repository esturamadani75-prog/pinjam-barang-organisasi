import 'package:flutter/material.dart';

import '../common/placeholder_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Detail Barang', owner: 'Estu');
}
