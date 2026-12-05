import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../theme/app_theme.dart';

/// Ikon cadangan per kategori, dipakai bila barang belum punya gambar.
IconData categoryIcon(String category) => switch (category) {
      'Elektronik' => Icons.videocam_outlined,
      'Audio' => Icons.speaker_outlined,
      'Kabel' => Icons.cable,
      'Kamera' => Icons.photo_camera_outlined,
      'Perlengkapan Acara' => Icons.celebration_outlined,
      _ => Icons.inventory_2_outlined,
    };

/// Hasil decode gambar base64 disimpan supaya tidak di-decode ulang
/// setiap kali daftar barang dibangun ulang.
final Map<int, Uint8List> _decodedCache = {};

/// Mengubah isi `image_url` menjadi [ImageProvider].
///
/// `image_url` bisa berisi:
/// - gambar yang dipilih dari perangkat, disimpan sebagai data URI
///   (`data:image/jpeg;base64,...`), atau
/// - URL publik (`https://...`) dari data lama.
///
/// Mengembalikan null bila kosong atau formatnya tidak dikenali.
ImageProvider? itemImageProvider(String source) {
  if (source.isEmpty) return null;
  if (source.startsWith('data:image')) {
    final comma = source.indexOf(',');
    if (comma < 0) return null;
    try {
      final bytes = _decodedCache.putIfAbsent(
        source.hashCode,
        () => base64Decode(source.substring(comma + 1)),
      );
      return MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }
  final uri = Uri.tryParse(source);
  if (uri != null && (uri.isScheme('http') || uri.isScheme('https'))) {
    return NetworkImage(source);
  }
  return null;
}

/// Gambar barang dari `image_url`.
///
/// Jika kosong atau gambar gagal dimuat, yang tampil ikon kategori.
/// Gambar disimpan langsung di dokumen Firestore (base64) karena
/// Firebase Storage membutuhkan paket Blaze.
class ItemImage extends StatelessWidget {
  const ItemImage({
    super.key,
    required this.item,
    this.width = 56,
    this.height = 56,
    this.radius = AppTheme.radius,
  });

  final Item item;
  final double width;
  final double height;

  /// Sudut gambar. Pakai 0 untuk gambar selebar layar.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconSize = height < 80 ? 28.0 : 64.0;
    final fallback = Container(
      width: width,
      height: height,
      color: colors.primary.withValues(alpha: 0.08),
      child: Icon(
        categoryIcon(item.category),
        size: iconSize,
        color: colors.primary,
      ),
    );

    final provider = itemImageProvider(item.imageUrl);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: provider == null
          ? fallback
          : Image(
              image: provider,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => fallback,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                  wasSynchronouslyLoaded || frame != null ? child : fallback,
            ),
    );
  }
}
