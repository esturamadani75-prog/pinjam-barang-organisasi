import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../theme/app_theme.dart';
import 'item_image.dart';

/// Kartu satu barang: gambar (atau ikon kategori), nama, kategori,
/// kondisi, dan stok.
class ItemCard extends StatelessWidget {
  const ItemCard({super.key, required this.item, this.onTap, this.trailing});

  final Item item;
  final VoidCallback? onTap;

  /// Widget tambahan di kanan kartu, misalnya tombol hapus di panel admin.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stockColor = item.isAvailable ? AppTheme.success : AppTheme.danger;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ItemImage(item: item, width: 64, height: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.category,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            item.condition,
                            style: textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          item.isAvailable
                              ? Icons.check_circle_rounded
                              : Icons.remove_circle_rounded,
                          size: 14,
                          color: stockColor,
                        ),
                        const SizedBox(width: 4),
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
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else if (onTap != null)
                Icon(Icons.chevron_right_rounded, color: colors.outline),
            ],
          ),
        ),
      ),
    );
  }
}
