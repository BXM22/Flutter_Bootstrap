import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Premium performance palette (aligned with Performance home mock).
const Color kPerfBackground = Color(0xFF11150A);
const Color kPerfPrimary = Color(0xFFCCFF80);
const Color kPerfOnPrimary = Color(0xFF213600);
const Color kPerfOnSurface = Color(0xFFE0E4D2);
const Color kPerfOnSurfaceVariant = Color(0xFFC2CAB0);
const Color kPerfSurfaceContainer = Color(0xFF1D2116);
const Color kPerfSurfaceContainerHigh = Color(0xFF272C1F);
const Color kPerfSurfaceVariant = Color(0xFF32362A);
const Color kPerfHeaderBar = Color(0xE6121212);

/// Remote image URLs used by the mock/performance UI.
/// Kept centralized to avoid duplication across screens.
const String kPerfAvatarUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCLgaPXnt5RN3PntRriET6E9ueHQGv7UP_-nN6zkwSbpm87DlVOqGUDGQf84I5nmUVa-9VsD2ft1rOQaRyGv24N0jHOk9YzQ3Y3zVOS6k65_xQ-3QXrRhqfG9Y8ZNQHSy_4zbrdgXUY17sbI4MaL389oOcnsy2jkzD9TIImixSrkfgnoIb4tRbYKZZ3f-N-vYSPd1zMKhCB6stygVnHJgV6hE0zJFN_wsIaiZtlDI0gpZNAue5-BTjemn3rLaUieZNgj1-H3dO9GoY';

const String kPerfSessionHeroUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuDVIw6o3ADAvdy-_tSqIr4F625bvKMFXRVluQtPf7lLUKOUvggYV8cge5F5U3eA1mY05XNtFMliyuM88OFtApiDADAXSPxOana_vo78wXTbS365B9JQFs8BI9ijg6Yl33rrDLPVshwT_TnT0bNDDGQqfnC03LoUDpjrkfsP9gwpqDBGzrKXtsewNjFKtB7sGoQJdq4wXNgWOu0yHkKbfpURBXoMeu24n3UDEuVmy2rQPeUq-Dw117zZQ2w5ATNFd4W7yR-ErXH00AM';

ThemeData buildDarkTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    visualDensity: VisualDensity.standard,
  );
  final scheme = ColorScheme.dark(
    surface: kPerfBackground,
    onSurface: kPerfOnSurface,
    primary: kPerfPrimary,
    onPrimary: kPerfOnPrimary,
    secondary: const Color(0xFFFFE083),
    onSecondary: const Color(0xFF3C2F00),
    tertiary: const Color(0xFFFEE7FF),
    error: const Color(0xFFFFB4AB),
    outline: const Color(0xFF8C947C),
    surfaceContainerHighest: kPerfSurfaceVariant,
    surfaceContainerHigh: kPerfSurfaceContainerHigh,
    surfaceContainer: kPerfSurfaceContainer,
  );

  final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
    headlineLarge: GoogleFonts.inter(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.02,
      height: 1.2,
      color: kPerfOnSurface,
    ),
    headlineMedium: GoogleFonts.inter(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.3,
      color: kPerfOnSurface,
    ),
    titleMedium: GoogleFonts.inter(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: kPerfOnSurface,
    ),
    bodyLarge: GoogleFonts.inter(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: kPerfOnSurface,
    ),
    bodyMedium: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: kPerfOnSurfaceVariant,
    ),
    labelLarge: GoogleFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0.5,
    ),
    labelSmall: GoogleFonts.inter(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.2,
      color: kPerfOnSurfaceVariant,
    ),
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: kPerfBackground,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: kPerfOnSurface,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: kPerfSurfaceContainer.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      backgroundColor: const Color(0xE6121212),
      indicatorColor: kPerfPrimary.withValues(alpha: 0.12),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? kPerfPrimary : Colors.white.withValues(alpha: 0.4),
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: selected ? kPerfPrimary : Colors.white.withValues(alpha: 0.4),
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kPerfPrimary,
        foregroundColor: kPerfOnPrimary,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          fontSize: 14,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kPerfSurfaceContainer,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
