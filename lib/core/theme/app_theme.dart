import 'package:flutter/material.dart';

class AppTheme {
  static const Color _brand = Color(0xFF0F766E);
  static const Color _brandDark = Color(0xFF0B5B56);
  static const Color _accent = Color(0xFFEA580C);
  static const Color _surfaceHighlight = Color(0xFFE6FFFA);

  static ThemeData lightTheme = _buildTheme(Brightness.light);
  static ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: _brand,
      brightness: brightness,
      primary: _brand,
      secondary: _accent,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF081211) : const Color(0xFFF5F7FB),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        foregroundColor: isDark ? Colors.white : const Color(0xFF172033),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : const Color(0xFF172033),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? const Color(0xFF0E1B1A) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF102322) : Colors.white,
        hintStyle: TextStyle(
          color: isDark ? Colors.white54 : const Color(0xFF7A8394),
        ),
        labelStyle: TextStyle(
          color: isDark ? Colors.white70 : const Color(0xFF5D6878),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _brand,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _brand.withValues(alpha: 0.4),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _brand,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _brandDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF16302D) : const Color(0xFF172033),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: isDark ? const Color(0xFF0C1716) : const Color(0xFFF9FBFF),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(28),
            bottomRight: Radius.circular(28),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? Colors.white12 : const Color(0xFFE7ECF3),
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: isDark ? Colors.white : const Color(0xFF172033),
        displayColor: isDark ? Colors.white : const Color(0xFF172033),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppColors(
          surfaceHighlight: _surfaceHighlight,
          success: Color(0xFF16A34A),
          warning: Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

class AppColors extends ThemeExtension<AppColors> {
  final Color surfaceHighlight;
  final Color success;
  final Color warning;

  const AppColors({
    required this.surfaceHighlight,
    required this.success,
    required this.warning,
  });

  @override
  ThemeExtension<AppColors> copyWith({
    Color? surfaceHighlight,
    Color? success,
    Color? warning,
  }) {
    return AppColors(
      surfaceHighlight: surfaceHighlight ?? this.surfaceHighlight,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  ThemeExtension<AppColors> lerp(
    covariant ThemeExtension<AppColors>? other,
    double t,
  ) {
    if (other is! AppColors) return this;
    return AppColors(
      surfaceHighlight:
          Color.lerp(surfaceHighlight, other.surfaceHighlight, t) ?? surfaceHighlight,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}
