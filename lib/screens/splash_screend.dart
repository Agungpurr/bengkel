import 'package:flutter/material.dart';
import 'dart:async';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  // Tambahkan 'const' dan 'key' supaya tidak error 'Public widgets should have a named key'
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Pindah ke halaman login setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'icon.png',
          width: 200,
          // Tambahkan ini supaya kalau gambar error, aplikasi tidak crash
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.image, size: 100),
        ),
      ),
    );
  }
}
