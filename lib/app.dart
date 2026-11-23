import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';

class OrgLoanApp extends StatelessWidget {
  const OrgLoanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ORGLOAN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF2F6BC6),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.root,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
