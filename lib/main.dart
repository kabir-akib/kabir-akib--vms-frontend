import 'package:flutter/material.dart';
import 'routing/app_routes.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.instance.loadTheme();
  runApp(const VmsApp());
}

/// Root widget of the Stark Group Vehicle Management System (VMS) frontend application.
class VmsApp extends StatelessWidget {
  const VmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Stark Group - Vehicle Management System',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.themeFor(ThemeController.instance.currentMode),
          initialRoute: AppRoutes.login,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
