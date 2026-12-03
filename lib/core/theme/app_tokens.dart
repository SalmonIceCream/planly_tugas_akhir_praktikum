import 'package:flutter/material.dart';


/// Nama merek. Logo sementara berupa teks (lihat widget Wordmark).
const appName = 'Planly';

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 20.0;
  static const xxl = 24.0, x3 = 32.0, x4 = 40.0;
  static const screenH = 20.0; // padding horizontal layar
}

class AppRadius {
  AppRadius._();
  static const card = 24.0;
  static const hero = 32.0; // kartu hero & bottom sheet
  static const input = 16.0;
  static const tile = 16.0; // ikon kecil
  static const pill = 100.0; // chip & tombol
}

class AppShadows {
  AppShadows._();
  /// Hampir datar: hitam 4%.
  static const card = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 24, offset: Offset(0, 8)),
  ];

  /// Untuk elemen oranye: oranye 25%.
  static const orange = [
    BoxShadow(color: Color(0x40F25C1F), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static const nav = [
    BoxShadow(color: Color(0x14000000), blurRadius: 28, offset: Offset(0, 10)),
  ];
}

/// Warna teks di atas gradien oranye.
const onOrange = Colors.white;