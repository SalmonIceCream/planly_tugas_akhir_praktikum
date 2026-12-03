import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/content_item.dart';

/// CRUD konten ke tabel `content_items` (dibatasi RLS: hanya campaign milik user).
class ContentRepository {
  ContentRepository(this._db);
  final SupabaseClient _db;

  Future<List<ContentItem>> fetchByCampaign(String campaignId) async {
    final rows = await _db
        .from('content_items')
        .select()
        .eq('campaign_id', campaignId)
        .order('scheduled_date', ascending: true)
        .order('scheduled_time', ascending: true);
    return rows.map<ContentItem>(ContentItem.fromMap).toList();
  }

  /// Semua konten milik user lintas campaign (untuk Calendar & Home).
  /// ponytail: tanpa filter tanggal; Supabase membatasi 1000 baris per query,
  /// tambahkan filter rentang tanggal jika data melebihi itu.
  Future<List<ContentItem>> fetchAll() async {
    final rows = await _db
        .from('content_items')
        .select()
        .order('scheduled_date', ascending: true)
        .order('scheduled_time', ascending: true);
    return rows.map<ContentItem>(ContentItem.fromMap).toList();
  }

  /// Mengembalikan id konten baru (dipakai untuk mencatat ledger).
  Future<String> create(ContentItem c) async {
    final row =
    await _db.from('content_items').insert(c.toMap()).select('id').single();
    return row['id'] as String;
  }

  Future<void> update(ContentItem c) async {
    await _db.from('content_items').update(c.toMap()).eq('id', c.id);
  }

  /// Hanya mengubah tanggal (kolom updated_at diperbarui oleh trigger database).
  Future<void> reschedule(String id, DateTime date) async {
    await _db
        .from('content_items')
        .update({'scheduled_date': date.toIso8601String().substring(0, 10)})
        .eq('id', id);
  }

  /// Unggah foto ke Supabase Storage (bucket `content-assets`) dan kembalikan
  /// URL publiknya. Path: <user_id>/<timestamp>.<ext>; policy storage hanya
  /// mengizinkan penulisan ke folder milik user sendiri.
  /// ponytail: file lama tidak dihapus saat foto diganti; tambahkan pembersihan
  /// jika kuota storage mulai penting.
  Future<String> uploadAsset(File file) async {
    final uid = _db.auth.currentUser!.id;
    final raw = file.path.split('.').last.toLowerCase();
    final ext = (raw == 'png' || raw == 'webp') ? raw : 'jpg';
    final mime = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _db.storage
        .from('content-assets')
        .upload(path, file, fileOptions: FileOptions(contentType: mime));
    return _db.storage.from('content-assets').getPublicUrl(path);
  }

  Future<void> setStatus(String id, String status) async {
    await _db.from('content_items').update({'status': status}).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _db.from('content_items').delete().eq('id', id);
  }
}

final contentRepositoryProvider = Provider<ContentRepository>(
      (ref) => ContentRepository(Supabase.instance.client),
);