import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    const pine = Color(0xFF0C5A3A);
    const moss = Color(0xFF2C8A5B);
    const mint = Color(0xFF9ED8A6);
    const sand = Color(0xFFF2E8D8);
    const charcoal = Color(0xFF13261B);
    const ink = Color(0xFF0D1811);

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: pine,
      onPrimary: Colors.white,
      secondary: moss,
      onSecondary: Colors.white,
      tertiary: mint,
      onTertiary: charcoal,
      error: const Color(0xFFBA4A34),
      onError: Colors.white,
      surface: isDark ? const Color(0xFF102018) : const Color(0xFFFFFBF5),
      onSurface: isDark ? const Color(0xFFF5F1E8) : ink,
      surfaceContainerHighest: isDark
          ? const Color(0xFF1B3427)
          : const Color(0xFFF3ECDE),
      onSurfaceVariant: isDark
          ? const Color(0xFFC9D5C9)
          : const Color(0xFF496255),
      outline: isDark ? const Color(0xFF486352) : const Color(0xFFC7D2C2),
      outlineVariant: isDark
          ? const Color(0xFF244032)
          : const Color(0xFFE0E7D8),
      shadow: Colors.black.withAlpha(isDark ? 92 : 31),
      scrim: Colors.black,
      inverseSurface: isDark ? sand : charcoal,
      onInverseSurface: isDark ? charcoal : sand,
      inversePrimary: mint,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF09120D)
          : const Color(0xFFF6F1E7),
    );

    final bodyTextTheme = GoogleFonts.ibmPlexSansTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: bodyTextTheme.copyWith(
        displayLarge: GoogleFonts.fraunces(
          textStyle: bodyTextTheme.displayLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -1.2,
          ),
        ),
        displayMedium: GoogleFonts.fraunces(
          textStyle: bodyTextTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
        headlineMedium: GoogleFonts.fraunces(
          textStyle: bodyTextTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        titleLarge: GoogleFonts.fraunces(
          textStyle: bodyTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.fraunces(
          color: colorScheme.onSurface,
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark
            ? colorScheme.surface.withAlpha(214)
            : colorScheme.surface.withAlpha(235),
        shadowColor: colorScheme.shadow,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      iconTheme: IconThemeData(color: colorScheme.onSurface),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? colorScheme.surfaceContainerHighest : Colors.white,
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
