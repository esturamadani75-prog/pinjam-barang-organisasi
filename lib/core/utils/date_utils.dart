/// Format tanggal berbahasa Indonesia, misalnya "26 Nov 2026".
///
/// Ditulis sendiri tanpa paket intl supaya tidak perlu inisialisasi data
/// locale di main.dart.
class AppDateUtils {
  AppDateUtils._();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static String formatDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  static String formatRange(DateTime start, DateTime end) =>
      '${formatDate(start)} – ${formatDate(end)}';
}
