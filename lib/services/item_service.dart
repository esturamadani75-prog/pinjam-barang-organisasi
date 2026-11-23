import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/item.dart';

/// Baca dan ubah data koleksi `items`.
///
/// Semua pengguna yang masuk boleh membaca; tambah, ubah, dan hapus hanya
/// berhasil untuk admin (diatur di firestore.rules).
class ItemService {
  ItemService._();

  static final ItemService instance = ItemService._();

  CollectionReference<Map<String, dynamic>> get _items =>
      FirebaseFirestore.instance.collection('items');

  /// Semua barang, urut nama, dan otomatis diperbarui saat data berubah.
  Stream<List<Item>> streamItems() {
    return _items.orderBy('name').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Item.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  /// Satu barang; menghasilkan null jika dokumennya sudah dihapus.
  Stream<Item?> streamItem(String id) {
    return _items.doc(id).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : Item.fromMap(doc.id, data);
    });
  }

  Future<Item?> getItem(String id) async {
    final doc = await _items.doc(id).get();
    final data = doc.data();
    return data == null ? null : Item.fromMap(doc.id, data);
  }

  Future<void> addItem(Item item) => _items.add(item.toMap());

  Future<void> updateItem(Item item) =>
      _items.doc(item.id).update(item.toUpdateMap());

  Future<void> deleteItem(String id) => _items.doc(id).delete();
}
