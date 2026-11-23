import 'package:flutter/material.dart';

import '../../models/item.dart';
import '../../screens/admin/admin_shell.dart';
import '../../screens/admin/item_form_screen.dart';
import '../../screens/auth/auth_gate.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/common/placeholder_screen.dart';
import '../../screens/member/borrow_form_screen.dart';
import '../../screens/member/item_detail_screen.dart';
import '../../screens/member/member_shell.dart';

/// Semua nama route aplikasi dan halaman yang dibuka oleh masing-masing route.
///
/// Halaman yang menerima data (misalnya ID barang) mengambilnya dari
/// `settings.arguments`, sehingga cukup dipanggil dengan:
/// `Navigator.pushNamed(context, AppRoutes.itemDetail, arguments: item.id)`.
class AppRoutes {
  AppRoutes._();

  static const String root = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String member = '/member';
  static const String admin = '/admin';

  /// Argumen: `String` ID barang.
  static const String itemDetail = '/item-detail';

  /// Argumen: objek `Item` yang akan dipinjam.
  static const String borrowForm = '/borrow-form';

  /// Argumen: `Item?`; null berarti tambah barang baru.
  static const String itemForm = '/admin/item-form';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case root:
        return _page(const AuthGate(), settings);
      case login:
        return _page(const LoginScreen(), settings);
      case register:
        return _page(const RegisterScreen(), settings);
      case member:
        return _page(const MemberShell(), settings);
      case admin:
        return _page(const AdminShell(), settings);
      case itemDetail:
        final itemId = settings.arguments as String;
        return _page(ItemDetailScreen(itemId: itemId), settings);
      case borrowForm:
        final item = settings.arguments as Item;
        return _page(BorrowFormScreen(item: item), settings);
      case itemForm:
        final item = settings.arguments as Item?;
        return _page(ItemFormScreen(item: item), settings);
      default:
        return _page(
          const PlaceholderScreen(
            title: 'Halaman tidak ditemukan',
            owner: '-',
          ),
          settings,
        );
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings settings) {
    return MaterialPageRoute<dynamic>(builder: (_) => child, settings: settings);
  }
}
