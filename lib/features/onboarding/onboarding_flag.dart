import 'package:shared_preferences/shared_preferences.dart';

/// Menandai bahwa onboarding sudah pernah dilihat (per perangkat).
/// Dimuat sekali di main() supaya redirect GoRouter bisa membacanya sinkron.
class OnboardingFlag {
  OnboardingFlag._();

  static const _key = 'onboarding_seen';
  static bool seen = true; // aman jika prefs gagal dibaca: jangan paksa onboarding

  static Future<void> load() async {
    try {
      seen = (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      seen = true;
    }
  }

  static Future<void> markSeen() async {
    seen = true;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {}
  }
}