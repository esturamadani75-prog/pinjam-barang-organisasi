import 'package:cloud_firestore/cloud_firestore.dart';

/// Model koleksi `items` (inventaris organisasi).
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.totalStock,
    required this.availableStock,
    required this.condition,
    this.imageUrl = '',
    this.createdAt,
  });

  /// Pilihan kategori di form barang admin.
  static const List<String> categories = [
    'Elektronik',
    'Audio',
    'Kabel',
    'Kamera',
    'Perlengkapan Acara',
    'Lainnya',
  ];

  /// Pilihan kondisi di form barang admin.
  static const List<String> conditions = [
    'Baik',
    'Rusak ringan',
    'Rusak berat',
  ];

  final String id;
  final String name;
  final String category;
  final String description;
  final int totalStock;
  final int availableStock;
  final String condition;
  final String imageUrl;
  final DateTime? createdAt;

  bool get isAvailable => availableStock > 0;

  /// Jumlah unit yang sedang dipinjam.
  int get borrowedCount => totalStock - availableStock;

  /// Angka dari Firestore bisa terbaca sebagai `int` atau `double`
  /// (misalnya `2.0` bila diketik manual di Console), jadi diubah lewat `num`.
  static int _toInt(dynamic value) => value is num ? value.toInt() : 0;

  factory Item.fromMap(String id, Map<String, dynamic> map) => Item(
        id: id,
        name: map['name']?.toString() ?? '',
        category: map['category']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        totalStock: _toInt(map['total_stock']),
        availableStock: _toInt(map['available_stock']),
        condition: map['condition']?.toString() ?? '',
        imageUrl: map['image_url']?.toString() ?? '',
        createdAt: (map['created_at'] as Timestamp?)?.toDate(),
      );

  /// Data lengkap untuk dokumen baru.
  Map<String, dynamic> toMap() => {
        ...toUpdateMap(),
        'created_at': createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
      };

  /// Data untuk mengubah dokumen yang sudah ada; `created_at` tidak disentuh.
  Map<String, dynamic> toUpdateMap() => {
        'name': name,
        'category': category,
        'description': description,
        'total_stock': totalStock,
        'available_stock': availableStock,
        'condition': condition,
        'image_url': imageUrl,
      };
}
