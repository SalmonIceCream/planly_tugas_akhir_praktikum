import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gradien khas Planly. Hanya untuk hero, orb, AI, CTA, progress, dan momen
/// sukses; jangan dipakai di balik teks padat, form, atau daftar.
/// Warna netralnya ikut [AppColors.dark], jadi satu instance cukup untuk dua mode.
@immutable
class AppGradients extends ThemeExtension<AppGradients> {
  const AppGradients();

  static AppGradients of(BuildContext context) =>
      Theme.of(context).extension<AppGradients>() ?? const AppGradients();

  /// Header Home: oranye -> terang -> krem -> kanvas.
  LinearGradient get headerWarm => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primary,
      AppColors.primaryLight,
      AppColors.cream,
      AppColors.background,
    ],
    stops: const [0, 0.35, 0.72, 1],
  );

  /// Badan orb.
  RadialGradient get glowOrb => const RadialGradient(
    center: Alignment(-0.25, -0.3),
    radius: 0.95,
    colors: [
      AppColors.primaryLight,
      AppColors.primary,
      AppColors.primaryDeep,
    ],
    stops: [0, 0.6, 1],
  );

  /// Halo lembut di sekeliling orb (lavender + peach, memudar transparan).
  RadialGradient get orbHalo => RadialGradient(
    colors: [
      AppColors.lavenderGlow.withValues(alpha: 0.55),
      AppColors.peach.withValues(alpha: 0.45),
      AppColors.peach.withValues(alpha: 0),
    ],
    stops: const [0, 0.5, 1],
  );

  /// Kartu AI.
  LinearGradient get aiSurface => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.cream, AppColors.peach.withValues(alpha: 0.4)],
  );

  /// Tombol utama & isi progress bar.
  LinearGradient get ctaButton => const LinearGradient(
    colors: [AppColors.primaryLight, AppColors.primary],
  );

  /// Latar ilustrasi sukses.
  RadialGradient get successBurst => RadialGradient(
    colors: [
      AppColors.peach.withValues(alpha: 0.9),
      AppColors.cream,
      AppColors.background,
    ],
    stops: const [0, 0.55, 1],
  );

  @override
  AppGradients copyWith() => const AppGradients();

  @override
  AppGradients lerp(ThemeExtension<AppGradients>? other, double t) => this;
}