import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/env.dart';

/// Pesan error siap tampil untuk fitur AI / kurs.
class AiException implements Exception {
  AiException(this.message);
  final String message;
  @override
  String toString() => message;
}

const _systemPrompt = '''
Kamu adalah Campaign Optimization Assistant untuk tim social media.
Analisis HANYA data JSON yang diberikan. Jangan mengarang angka atau postingan.
Balas HANYA dengan JSON valid dengan bentuk:
{
  "recommendation": "promote" | "hold",
  "target_media_id": "<id dari posts>" | null,
  "reason": "alasan singkat (maks 3 kalimat) yang menyebut angka dari data",
  "budget_min": <integer IDR>,
  "budget_max": <integer IDR>,
  "duration_days": <integer 1-14>,
  "objective": "reach" | "engagement" | "traffic" | "conversion",
  "insights": [ {"type": "content" | "campaign" | "ads", "text": "saran konkret"} ]
}
Aturan:
- budget_max tidak boleh melebihi budget_remaining.
- Pilih "promote" hanya jika ada postingan dengan engagement_rate atau reach di atas rata-rata dan budget_remaining > 0.
- Jika data kurang, pilih "hold", budget 0, dan jelaskan data apa yang kurang.
- insights maksimal 3, dalam Bahasa Indonesia, jelaskan alasannya berdasarkan data.
- Ini rekomendasi perencanaan, bukan eksekusi iklan.
''';

class GroundedAnswer {
  const GroundedAnswer(this.text, this.sources);
  final String text;
  final List<String> sources; // domain sumber dari Google Search
}

/// Panggilan ke LLM (Gemini). API key dibaca dari .env (LLM_API_KEY)
/// atau dari penyimpanan terenkripsi jika pengguna menginput key khusus.
class AiRepository {
  AiRepository(this._store, [Dio? dio])
      : _dio = dio ??
      Dio(BaseOptions(
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
      ));

  // Alias "latest" selalu menunjuk model Flash-Lite aktif (tier gratis), jadi
  // tidak 404 saat Google memensiunkan versi lama. Bisa diganti lewat LLM_MODEL.
  static String get _model =>
      Env.llmModel.isEmpty ? 'gemini-flash-lite-latest' : Env.llmModel;
  static const _kKey = 'gemini_key';

  final FlutterSecureStorage _store;
  final Dio _dio;

  Future<String?> _getKey() async {
    final customKey = await _store.read(key: _kKey);
    if (customKey != null && customKey.trim().isNotEmpty) {
      return customKey.trim();
    }
    final envKey = Env.llmApiKey;
    if (envKey.isNotEmpty) {
      return envKey;
    }
    return null;
  }

  Future<bool> hasKey() async {
    final key = await _getKey();
    return key != null && key.isNotEmpty;
  }

  Future<void> saveKey(String key) => _store.write(key: _kKey, value: key.trim());
  Future<void> clearKey() => _store.delete(key: _kKey);

  /// Satu panggilan LLM yang mengembalikan objek JSON (mode JSON Gemini).
  Future<Map<String, dynamic>> json({
    required String system,
    required String prompt,
    double temperature = 0.7,
  }) async {
    final key = await _getKey();
    if (key == null || key.isEmpty) {
      throw AiException('API key AI belum diisi di .env (LLM_API_KEY).');
    }

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/models/$_model:generateContent',
        options: Options(headers: {'x-goog-api-key': key}),
        data: {
          'systemInstruction': {
            'parts': [
              {'text': system}
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt}
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'temperature': temperature,
          },
        },
      );
      final cand = (res.data?['candidates'] as List?)?.firstOrNull as Map?;
      final parts = (cand?['content']?['parts'] as List?) ?? const [];
      final text = parts.map((p) => (p as Map)['text'] ?? '').join();
      try {
        // Gemini kadang membungkus objek dalam array satu elemen.
        final out = jsonDecode(text);
        return (out is List ? out.first : out) as Map<String, dynamic>;
      } catch (_) {
        throw AiException('Jawaban AI tidak bisa dibaca. Coba lagi.');
      }
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  /// Kirim data terstruktur, terima JSON rekomendasi.
  Future<Map<String, dynamic>> recommend(Map<String, dynamic> input) async {
    return json(system: _systemPrompt, prompt: jsonEncode(input));
  }

  /// Pesan error yang menyebut penyebab sebenarnya (kode HTTP + pesan dari Google).
  static AiException _fromDio(DioException e) {
    final code = e.response?.statusCode;
    final data = e.response?.data;
    String? detail;
    if (data is Map) {
      final err = data['error'];
      if (err is Map) {
        detail = err['message'] as String?;
      }
    }
    final tail = detail == null ? '' : '\n($code) $detail';

    if (code == 429) return AiException('Kuota AI habis. Coba lagi beberapa saat.$tail');
    if (code == 400 || code == 403) {
      return AiException('Permintaan ditolak Google. Periksa API key dan akses model.$tail');
    }
    if (code == 404) return AiException('Model AI tidak ditemukan.$tail');
    if (code != null && code >= 500) {
      return AiException('Server AI sedang bermasalah. Coba lagi nanti.$tail');
    }
    if (e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return AiException('AI terlalu lama merespons. Coba lagi.');
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return AiException('Tidak bisa menghubungi AI. Periksa koneksi internet kamu.');
    }
    return AiException('Gagal memanggil AI (${e.type.name}).$tail');
  }

  /// Jawaban teks Gemini yang didasarkan pada Google Search (informasi terbaru).
  Future<GroundedAnswer> grounded({
    required String system,
    required String prompt,
    double temperature = 0.9,
  }) async {
    final key = await _getKey();
    if (key == null || key.isEmpty) {
      throw AiException('API key AI belum diisi di .env (LLM_API_KEY).');
    }

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/models/$_model:generateContent',
        options: Options(headers: {'x-goog-api-key': key}),
        data: {
          'systemInstruction': {
            'parts': [
              {'text': system}
            ],
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt}
              ],
            },
          ],
          'tools': [
            {'google_search': {}}
          ],
          'generationConfig': {'temperature': temperature},
        },
      );
      final cand = (res.data?['candidates'] as List?)?.firstOrNull as Map?;
      final parts = (cand?['content']?['parts'] as List?) ?? const [];
      final text = parts.map((p) => (p as Map)['text'] ?? '').join();
      if (text.trim().isEmpty) {
        throw AiException('AI tidak mengembalikan jawaban. Coba lagi.');
      }
      final chunks = (cand?['groundingMetadata']?['groundingChunks'] as List?) ?? const [];
      final sources = <String>{
        for (final c in chunks)
          if (((c as Map)['web']?['title'] as String?)?.isNotEmpty ?? false)
            c['web']['title'] as String,
      }.toList();
      return GroundedAnswer(text, sources);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }
}

final aiRepositoryProvider = Provider<AiRepository>(
  (ref) => AiRepository(const FlutterSecureStorage()),
);
