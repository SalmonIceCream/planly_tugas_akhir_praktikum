import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Satu keluarga font (Plus Jakarta Sans). Judul besar tapi ringan:
/// weight regular/medium dengan letter-spacing rapat.
class AppTextStyles {
  AppTextStyles._();

  static TextTheme get textTheme {
    final base = GoogleFonts.plusJakartaSansTextTheme(
        AppColors.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme);
    final ink = AppColors.ink;
    return base.copyWith(
      // display 40 — judul hero (nama campaign, "Weekly goal")
      displayLarge: base.displayLarge?.copyWith(
          fontSize: 40, fontWeight: FontWeight.w500, letterSpacing: -1.2, height: 1.1, color: ink),
      // headline 28 — judul layar. displaySmall ikut ukuran ini supaya layar lama ikut ter-reskin.
      displaySmall: base.displaySmall?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.6, height: 1.2, color: ink),
      headlineMedium: base.headlineMedium?.copyWith(
          fontSize: 28, fontWeight: FontWeight.w600, letterSpacing: -0.6, height: 1.2, color: ink),
      // title 20 — judul kartu
      titleLarge: base.titleLarge?.copyWith(
          fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3, color: ink),
      // judul konten di daftar
      titleMedium: base.titleMedium?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w600, color: ink),
      bodyLarge: base.bodyLarge?.copyWith(
          fontSize: 16, fontWeight: FontWeight.w500, color: ink),
      bodyMedium: base.bodyMedium?.copyWith(
          fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: AppColors.textSecondary),
      // label 13 — chip & tombol
      labelLarge: base.labelLarge?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      // caption 12 — timestamp, meta
      bodySmall: base.bodySmall?.copyWith(
          fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textTertiary),
    );
  }

  /// Angka metrik besar (75%, 24.5K, 8.42%). Tenang, bukan tebal.
  static TextStyle stat({double size = 36, Color? color}) =>
      GoogleFonts.plusJakartaSans(
          fontSize: size, fontWeight: FontWeight.w500, letterSpacing: -1.0, height: 1.1, color: color ?? AppColors.ink);
}