import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/backup_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _requestPermissions();
  await BackupManager.instance.autoBackup();
  await _createLaporanFolders();
  runApp(const MyApp());
}

Future<void> _requestPermissions() async {
  final cameraStatus = await Permission.camera.status;
  if (!cameraStatus.isGranted) {
    await Permission.camera.request();
  }
}

Future<void> _createLaporanFolders() async {
  try {
    final directory = await getApplicationDocumentsDirectory();
    final excelDir = Directory('${directory.path}/GoldenWheel/Laporan/Excel');
    if (!await excelDir.exists()) {
      await excelDir.create(recursive: true);
    }
    final pdfDir = Directory('${directory.path}/GoldenWheel/Laporan/PDF');
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }
  } catch (e) {
    print('Error creating Laporan folders: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Golden Wheel',
            debugShowCheckedModeBanner: false,
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            themeMode: themeProvider.themeMode,
            // Mengarahkan home ke Initializer (Splash logic)
            home: const AppInitializer(),
          );
        },
      ),
    );
  }
}

// Widget baru untuk menangani logika Splash Screen
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _startSplashScreen();
  }

  void _startSplashScreen() async {
    // Menunggu selama 3 detik (durasi splash screen)
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Tampilan saat Loading (Splash Screen)
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white, // Ganti sesuai tema brand kamu
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ganti 'assets/icon.png' dengan path logo Golden Wheel kamu
              Image.asset('icon.png', width: 150),
              const SizedBox(height: 20),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
            ],
          ),
        ),
      );
    }

    // 2. Tampilan setelah Loading selesai (Cek Auth)
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoggedIn) {
          return const DashboardScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
