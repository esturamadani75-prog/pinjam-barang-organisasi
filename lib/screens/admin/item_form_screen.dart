import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../common/placeholder_screen.dart';

class ItemFormScreen extends StatelessWidget {
  const ItemFormScreen({super.key, this.item});

  /// Null berarti menambah barang baru.
  final Item? item;

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Form Barang', owner: 'Ramdhoni');
}
