import 'dart:async';

import 'package:flutter/material.dart';

import '../../utils/app_theme.dart';
import 'login_screen.dart';

/// Halaman Splash Screen pembuka aplikasi Smart Attendance (PRD 5.2).
/// Mengarahkan pengguna ke halaman Login setelah jeda singkat.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  size: 44,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Smart Attendance',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.surfaceWhite,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Aplikasi Presensi Digital',
                style: TextStyle(fontSize: 14, color: Color(0xFFDBEAFE)),
              ),
              const SizedBox(height: 28),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.surfaceWhite,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
