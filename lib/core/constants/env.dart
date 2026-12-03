import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Akses terpusat ke nilai di file `.env`.
/// Tidak ada API key yang di-hardcode di kode; semuanya dibaca saat runtime.
class Env {
  Env._();

  // ===== Wajib (Phase 1) =====
  static String get supabaseUrl => _require('SUPABASE_URL');
  static String get supabaseAnonKey => _require('SUPABASE_ANON_KEY');

  // ===== Opsional (diisi saat phase terkait dikerjakan) =====
  static String get instagramAccessToken => _optional('INSTAGRAM_ACCESS_TOKEN');
  static String get instagramBusinessId => _optional('INSTAGRAM_BUSINESS_ID');
  static String get llmApiKey => _optional('LLM_API_KEY');
  static String get llmModel => _optional('LLM_MODEL'); // kosong = model bawaan
  static String get exchangeRateApiKey => _optional('EXCHANGE_RATE_API_KEY');

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.trim().isEmpty) {
      throw StateError(
        'Variabel "$key" belum diisi di file .env. '
            'Pastikan .env ada di root project dan terdaftar di pubspec.yaml (assets).',
      );
    }
    return value.trim();
  }

  static String _optional(String key) => (dotenv.env[key] ?? '').trim();
}// Env Config Placeholder
