import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // In Chrome, sqflite needs the web (WebAssembly SQLite) factory. On Android
  // and iOS the normal sqflite is used. The data is saved in the browser's
  // IndexedDB, so run on the SAME port every time (see README).
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
  runApp(const ShelterApp());
}

class ShelterApp extends StatelessWidget {
  const ShelterApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ThemeData is defined ONCE (AppTheme.light) and applied to the whole app.
    return MaterialApp(
      title: 'SafeHaven',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const OnboardingScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const DashboardScreen(),
      },
    );
  }
}
