import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'utils/app_theme.dart';

/// Flag kompilasi opsional untuk mode demo web statis tanpa menginisialisasi Firebase.
const bool _useDummyMode = bool.fromEnvironment(
  'DUMMY_MODE',
  defaultValue: false,
);

/// Titik masuk utama aplikasi Smart Attendance.
/// Inisialisasi Firebase dipertahankan untuk Android/iOS/Web/Windows tanpa mengubah konfigurasi.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!_useDummyMode &&
      (kIsWeb || defaultTargetPlatform != TargetPlatform.linux)) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  runApp(const MyApp());
}

/// Widget root aplikasi Smart Attendance dengan tema biru-putih Material 3.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.skipSplash = false});

  /// Digunakan oleh pengujian widget agar dapat langsung menuju [LoginScreen].
  final bool skipSplash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Attendance',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildAppTheme(),
      home: skipSplash ? const LoginScreen() : const SplashScreen(),
    );
  }
}
