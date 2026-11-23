import 'package:flutter/material.dart';

/// Halaman sementara untuk bagian yang belum dikerjakan.
///
/// Setiap file halaman dibuat dulu dengan isi ini supaya route dan menu
/// tidak error. Pemilik halaman nanti mengganti seluruh isi file tersebut.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.owner,
  });

  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction, size: 56, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                'Segera hadir — dikerjakan $owner',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
