import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

/// true = mode gelap. Pilihan disimpan di perangkat (default: terang).
class ThemeController extends Notifier<bool> {
  static const _key = 'dark_mode';

  /// Dipanggil di main() sebelum runApp supaya frame pertama sudah benar.
  static Future<void> load() async {
    AppColors.dark = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
  }

  @override
  bool build() => AppColors.dark;

  Future<void> setDark(bool on) async {
    AppColors.dark = on;
    state = on;
    await (await SharedPreferences.getInstance()).setBool(_key, on);
  }
}

final darkModeProvider = NotifierProvider<ThemeController, bool>(ThemeController.new);
