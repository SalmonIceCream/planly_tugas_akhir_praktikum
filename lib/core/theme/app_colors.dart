import 'package:flutter/material.dart';

/// Token warna Planly (terang & gelap). Oranye = warna pahlawan; sisanya netral hangat.
/// Aturan: maksimal satu elemen oranye kuat per bagian layar; state terpilih
/// memakai ink (hitam), aksi utama memakai oranye.
class AppColors {
  AppColors._();

  /// Mode gelap aktif? Diatur oleh [ThemeController]; warna netral di bawah
  /// (getter) ikut berubah, warna merek tetap.
  static bool dark = false;

  /// Teks/ikon di atas blok berwarna [ink] (chip terpilih, snackbar, InkButton).
  static Color get onInk => dark ? const Color(0xFF141210) : const Color(0xFFFFFFFF);

  /// Teks/ikon oranye di atas latar oranye lembut ([primarySoft], [peach]) dan
  /// tombol teks. Oranye tua kurang terbaca di latar gelap.
  static Color get onSoft => dark ? primaryLight : primaryDeep;

  /// Garis penghubung timeline / tahap yang belum dicapai.
  static Color get line => dark ? const Color(0xFF45403A) : const Color(0xFFDDD8CC);

  // Oranye merek
  static const primary = Color(0xFFF25C1F);
  static const primaryDeep = Color(0xFFD9480F);
  static const primaryLight = Color(0xFFFF8A4C);
  static const coral = Color(0xFFFF8A65);
  static const blush = Color(0xFFF7B3B8);
  static Color get peach => dark ? const Color(0xFF4A2B1C) : const Color(0xFFFFD9C2);
  static Color get cream => dark ? const Color(0xFF2B1E16) : const Color(0xFFFFF4EC);

  /// Hanya untuk halo di sekitar orb.
  static const lavenderGlow = Color(0xFFD9CCFF);

  // Netral
  static Color get background => dark ? const Color(0xFF141210) : const Color(0xFFF7F5F2);
  static Color get surface => dark ? const Color(0xFF1F1C19) : const Color(0xFFFFFFFF);
  static Color get surfaceMuted => dark ? const Color(0xFF2B2723) : const Color(0xFFF0EDE9);
  static Color get ink => dark ? const Color(0xFFF5F1EC) : const Color(0xFF111111);
  static Color get textSecondary => dark ? const Color(0xFFB5AEA6) : const Color(0xFF6B6B6B);
  static Color get textTertiary => dark ? const Color(0xFF837C75) : const Color(0xFFA3A09C);
  static Color get divider => dark ? const Color(0xFF2F2A26) : const Color(0xFFECE8E4);

  // Semantik (redup, tidak pernah lebih keras dari oranye)
  static const success = Color(0xFF2E9E6A);
  static const warning = Color(0xFFE8A317);
  static const error = Color(0xFFD64545);

  // Palet pillar konten (earthy, serasi dengan oranye)
  static Color get pillar1 => dark ? const Color(0xFF9B6A5C) : const Color(0xFF4A2C25);
  static const pillar2 = Color(0xFF9A4A12);
  static const pillar3 = Color(0xFF7C9A2E);
  static const pillar4 = Color(0xFFE58AD6);
  static const pillar5 = Color(0xFFF25C1F);
  static const pillar6 = Color(0xFFC9B8A8);

  // ---- Alias nama lama, supaya layar yang belum di-reskin tetap jalan ----
  static Color get inkSoft => textSecondary;
  static Color get primarySoft => dark ? const Color(0xFF3B2417) : const Color(0xFFFFE6D6);
  static const danger = error;
  static const info = Color(0xFF5B8DEF);
}