import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/ig_models.dart';
import '../../../l10n/l10n.dart';

/// Pesan error siap tampil dari Instagram API / jaringan.
class IgException implements Exception {
  IgException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Semua panggilan ke Instagram API ada di sini.
/// Token disimpan terenkripsi (Keychain / Android Keystore), TIDAK di kode.
class InstagramRepository {
  InstagramRepository(this._store, [Dio? dio])
      : _dio = dio ??
      Dio(BaseOptions(
        // ponytail: versi API dipatok manual; naikkan jika Meta
        // menghentikan versi ini (cek developers.facebook.com/docs/graph-api/changelog).
        baseUrl: 'https://graph.instagram.com/v23.0',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
      ));

  static const _kToken = 'ig_token';

  final FlutterSecureStorage _store;
  final Dio _dio;

  Future<bool> hasToken() async => (await _store.read(key: _kToken)) != null;

  Future<void> saveToken(String token) =>
      _store.write(key: _kToken, value: token.trim());

  Future<void> clear() => _store.delete(key: _kToken);

  Future<Map<String, dynamic>> _get(
      String path, Map<String, dynamic> params) async {
    final token = await _store.read(key: _kToken);
    if (token == null) throw IgException(l10n.igNotConnected);
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {...params, 'access_token': token},
      );
      return res.data ?? {};
    } on DioException catch (e) {
      final apiMsg = (e.response?.data is Map)
          ? (e.response!.data['error']?['message'] as String?)
          : null;
      throw IgException(apiMsg ??
          l10n.igConnectFailed);
    }
  }

  Future<IgAccount> account() async => IgAccount.fromMap(
      await _get('/me', {'fields': 'username,followers_count,media_count'}));

  /// Reach akun per hari untuk [days] hari terakhir (maksimal 30).
  Future<List<IgDailyReach>> dailyReach(int days) async {
    final now = DateTime.now();
    final res = await _get('/me/insights', {
      'metric': 'reach',
      'period': 'day',
      'since': now.subtract(Duration(days: days)).millisecondsSinceEpoch ~/ 1000,
      'until': now.millisecondsSinceEpoch ~/ 1000,
    });
    final data = res['data'] as List? ?? const [];
    if (data.isEmpty) return const [];
    final values = (data.first['values'] as List?) ?? const [];
    return [
      for (final v in values)
        IgDailyReach(
          DateTime.parse(v['end_time'] as String).toLocal(),
          (v['value'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  /// Total metrik akun untuk [days] hari terakhir (maksimal 30): nama -> nilai.
  /// Berbeda dari [media]: ini mencakup aktivitas pada postingan lama juga.
  Future<Map<String, int>> accountTotals(int days) async {
    final now = DateTime.now();
    final res = await _get('/me/insights', {
      'metric': 'views,accounts_engaged,total_interactions,likes,comments,saves,shares',
      'period': 'day',
      'metric_type': 'total_value',
      'since': now.subtract(Duration(days: days)).millisecondsSinceEpoch ~/ 1000,
      'until': now.millisecondsSinceEpoch ~/ 1000,
    });
    return {
      for (final d in (res['data'] as List? ?? const []))
        d['name'] as String: ((d['total_value']?['value']) as num?)?.toInt() ?? 0,
    };
  }

  /// Postingan dalam [days] hari terakhir + insight masing-masing.
  /// ponytail: hanya 50 postingan terbaru dan 1 request insight per postingan;
  /// pakai paginasi/caching di Supabase (tabel content_performance) jika akun besar.
  Future<List<IgMedia>> media(int days) async {
    final res = await _get('/me/media', {
      'fields': 'id,caption,media_type,permalink,timestamp,like_count,'
          'comments_count,thumbnail_url,media_url',
      'limit': 50,
    });
    final since = DateTime.now().subtract(Duration(days: days));
    final rows = ((res['data'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .where((m) => DateTime.parse(m['timestamp'] as String)
        .toLocal()
        .isAfter(since))
        .toList();

    return Future.wait(rows.map((m) async =>
        IgMedia.fromMap(m, await _mediaInsights(m['id'] as String))));
  }

  /// Jika satu postingan menolak metrik (mis. dibuat sebelum 2018), metriknya
  /// dibiarkan kosong supaya postingan lain tetap tampil.
  Future<Map<String, int>> _mediaInsights(String id) async {
    try {
      final res = await _get('/$id/insights', {
        'metric': 'reach,saved,shares,total_interactions',
      });
      return {
        for (final d in (res['data'] as List? ?? const []))
          d['name'] as String: ((d['values'] as List).first['value'] as num).toInt(),
      };
    } on IgException {
      return {};
    }
  }
}

final instagramRepositoryProvider = Provider<InstagramRepository>(
      (ref) => InstagramRepository(const FlutterSecureStorage()),
);