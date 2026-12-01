import 'package:flutter/material.dart';

import '../../models/borrowing.dart';

/// Label berwarna dengan ikon untuk status peminjaman.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final BorrowStatus status;

  static Color colorOf(BorrowStatus status) => switch (status) {
        BorrowStatus.pending => const Color(0xFFE08A00),
        BorrowStatus.approved => const Color(0xFF1E8E5A),
        BorrowStatus.rejected => const Color(0xFFD14343),
        BorrowStatus.returned => const Color(0xFF5B6B82),
      };

  static IconData iconOf(BorrowStatus status) => switch (status) {
        BorrowStatus.pending => Icons.hourglass_top_rounded,
        BorrowStatus.approved => Icons.check_circle_rounded,
        BorrowStatus.rejected => Icons.cancel_rounded,
        BorrowStatus.returned => Icons.assignment_turned_in_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final color = colorOf(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconOf(status), size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
