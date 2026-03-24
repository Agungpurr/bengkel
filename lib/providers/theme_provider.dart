import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  // ─── Gold & White Light Theme ───────────────────────────────────────────────
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme(
      brightness: Brightness.light,
      primary: const Color(0xFFB8860B), // Dark goldenrod
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFFFF8DC), // Cornsilk
      onPrimaryContainer: const Color(0xFF7A5800),
      secondary: const Color(0xFFD4AF37), // Metallic gold
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFFF3CD),
      onSecondaryContainer: const Color(0xFF5C4000),
      tertiary: const Color(0xFFC9A84C),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFFFF0B3),
      onTertiaryContainer: const Color(0xFF4A3500),
      error: const Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: Colors.white,
      onSurface: const Color(0xFF1C1B00),
      surfaceContainerHighest: const Color(0xFFFFF8DC),
      onSurfaceVariant: const Color(0xFF4D4300),
      outline: const Color(0xFFD4AF37),
      outlineVariant: const Color(0xFFE8D5A3),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: const Color(0xFF322F00),
      onInverseSurface: const Color(0xFFFFF8DC),
      inversePrimary: const Color(0xFFFFD700),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFDF5), // Warm white
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Color(0xFFB8860B), // Dark goldenrod
      foregroundColor: Colors.white,
      shadowColor: Color(0x33B8860B),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE8D5A3)),
      ),
      shadowColor: const Color(0x1AB8860B),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: const Color(0xFFB8860B),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFB8860B),
        side: const BorderSide(color: Color(0xFFB8860B)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFB8860B),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE8D5A3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE8D5A3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFB8860B), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFBA1A1A)),
      ),
      labelStyle: const TextStyle(color: Color(0xFF7A5800)),
      hintStyle: TextStyle(color: const Color(0xFFB8860B).withOpacity(0.5)),
      prefixIconColor: const Color(0xFFB8860B),
      suffixIconColor: const Color(0xFFB8860B),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 2,
      backgroundColor: Color(0xFFB8860B),
      foregroundColor: Colors.white,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFFFF8DC),
      selectedColor: const Color(0xFFD4AF37),
      labelStyle: const TextStyle(color: Color(0xFF5C4000)),
      side: const BorderSide(color: Color(0xFFE8D5A3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE8D5A3),
      thickness: 1,
    ),
    iconTheme: const IconThemeData(color: Color(0xFFB8860B)),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFB8860B),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFB8860B);
        return Colors.grey.shade400;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFE8D5A3);
        return Colors.grey.shade200;
      }),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFB8860B);
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(Colors.white),
      side: const BorderSide(color: Color(0xFFB8860B)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFB8860B);
        return const Color(0xFFB8860B);
      }),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Color(0xFFB8860B),
      unselectedLabelColor: Color(0xFF9E7D00),
      indicatorColor: Color(0xFFB8860B),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFFB8860B),
      unselectedItemColor: Color(0xFFCFBF80),
      elevation: 8,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFFFF8DC),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Color(0xFFB8860B));
        }
        return const IconThemeData(color: Color(0xFFCFBF80));
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
              color: Color(0xFFB8860B), fontWeight: FontWeight.w600);
        }
        return const TextStyle(color: Color(0xFFCFBF80));
      }),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF322F00),
      contentTextStyle: TextStyle(color: Color(0xFFFFD700)),
      actionTextColor: Color(0xFFFFD700),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE8D5A3)),
      ),
    ),
  );

  // ─── Gold & Dark (Dark Mode) Theme ─────────────────────────────────────────
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme(
      brightness: Brightness.dark,
      primary: const Color(0xFFFFD700), // Pure gold
      onPrimary: const Color(0xFF3A2D00),
      primaryContainer: const Color(0xFF5C4500),
      onPrimaryContainer: const Color(0xFFFFE57F),
      secondary: const Color(0xFFD4AF37), // Metallic gold
      onSecondary: const Color(0xFF3A2D00),
      secondaryContainer: const Color(0xFF4A3800),
      onSecondaryContainer: const Color(0xFFFFDF80),
      tertiary: const Color(0xFFC9A84C),
      onTertiary: const Color(0xFF2A1E00),
      tertiaryContainer: const Color(0xFF3D2E00),
      onTertiaryContainer: const Color(0xFFFFCF6B),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF1A1600), // Very dark warm black
      onSurface: const Color(0xFFFFF8DC),
      surfaceContainerHighest: const Color(0xFF2E2800),
      onSurfaceVariant: const Color(0xFFCFBF80),
      outline: const Color(0xFF7A6500),
      outlineVariant: const Color(0xFF4D3D00),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: const Color(0xFFFFF8DC),
      onInverseSurface: const Color(0xFF322F00),
      inversePrimary: const Color(0xFFB8860B),
    ),
    scaffoldBackgroundColor: const Color(0xFF12100A), // Deep warm black
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Color(0xFF1A1600),
      foregroundColor: Color(0xFFFFD700),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF1A1600),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF4D3D00)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: const Color(0xFFFFD700),
        foregroundColor: const Color(0xFF3A2D00),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFFFD700),
        side: const BorderSide(color: Color(0xFFFFD700)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFFFFD700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1A1600),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4D3D00)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF4D3D00)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFFFB4AB)),
      ),
      labelStyle: const TextStyle(color: Color(0xFFCFBF80)),
      hintStyle: const TextStyle(color: Color(0xFF7A6500)),
      prefixIconColor: const Color(0xFFFFD700),
      suffixIconColor: const Color(0xFFFFD700),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      elevation: 2,
      backgroundColor: Color(0xFFFFD700),
      foregroundColor: Color(0xFF3A2D00),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF2E2800),
      selectedColor: const Color(0xFF5C4500),
      labelStyle: const TextStyle(color: Color(0xFFFFE57F)),
      side: const BorderSide(color: Color(0xFF4D3D00)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF4D3D00),
      thickness: 1,
    ),
    iconTheme: const IconThemeData(color: Color(0xFFFFD700)),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFFFD700),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFFFD700);
        return const Color(0xFF7A6500);
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFF5C4500);
        return const Color(0xFF2E2800);
      }),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFFFD700);
        return Colors.transparent;
      }),
      checkColor: WidgetStateProperty.all(const Color(0xFF3A2D00)),
      side: const BorderSide(color: Color(0xFFFFD700)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected))
          return const Color(0xFFFFD700);
        return const Color(0xFFFFD700);
      }),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Color(0xFFFFD700),
      unselectedLabelColor: Color(0xFF7A6500),
      indicatorColor: Color(0xFFFFD700),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1A1600),
      selectedItemColor: Color(0xFFFFD700),
      unselectedItemColor: Color(0xFF7A6500),
      elevation: 8,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF1A1600),
      indicatorColor: const Color(0xFF5C4500),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Color(0xFFFFD700));
        }
        return const IconThemeData(color: Color(0xFF7A6500));
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
              color: Color(0xFFFFD700), fontWeight: FontWeight.w600);
        }
        return const TextStyle(color: Color(0xFF7A6500));
      }),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF2E2800),
      contentTextStyle: TextStyle(color: Color(0xFFFFE57F)),
      actionTextColor: Color(0xFFFFD700),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF1A1600),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF4D3D00)),
      ),
    ),
  );

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
  }

  Future<void> toggleTheme() async {
    if (_themeMode == ThemeMode.light) {
      await setThemeMode(ThemeMode.dark);
    } else {
      await setThemeMode(ThemeMode.light);
    }
  }
}
