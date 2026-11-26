import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../theme/app_theme.dart';

/// Kartu satu barang: ikon kategori, nama, kategori, kondisi, dan stok.
class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item, this.onTap, this.trailing});

  final Item item;
  final VoidCallback? onTap;

  /// Widget tambahan di kanan kartu, misalnya tombol hapus di panel admin.
  final Widget? trailing;

  static IconData _iconFor(String category) => switch (category) {
        'Elektronik' => Icons.videocam_outlined,
        'Audio' => Icons.speaker_outlined,
        'Kabel' => Icons.cable,
        'Kamera' => Icons.photo_camera_outlined,
        'Perlengkapan Acara' => Icons.celebration_outlined,
        _ => Icons.inventory_2_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stockColor = item.isAvailable ? colors.primary : AppTheme.danger;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                ),
                child: Icon(_iconFor(item.category), color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.category} · ${item.condition}',
                      style: textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.isAvailable
                          ? 'Tersedia ${item.availableStock} dari ${item.totalStock}'
                          : 'Stok habis',
                      style: textTheme.bodySmall?.copyWith(
                        color: stockColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
