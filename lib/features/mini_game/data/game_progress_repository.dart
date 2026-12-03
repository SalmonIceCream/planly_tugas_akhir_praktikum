import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/game_progress.dart';

/// Penyimpanan progres game, dua lapis:
///  1. Hive (local database, Modul 6): selalu tersedia, juga saat offline.
///  2. Supabase `game_progress`: cadangan per akun, supaya progres tidak
///     hilang saat ganti perangkat / install ulang. Best effort: kegagalan
///     jaringan tidak pernah mengganggu permainan.
class GameProgressRepository {
  static const boxName = 'game_progress';
  static const _table = 'game_progress';
  static const _legacyDoneKey = 'brick_migrated_to_hive';

  /// Dipanggil sekali di main() sebelum runApp.
  static Future<void> initLocal() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(GameProgressAdapter());
    }
    await Hive.openBox<GameProgress>(boxName);
  }

  Box<GameProgress> get _box => Hive.box<GameProgress>(boxName);
  SupabaseClient get _client => Supabase.instance.client;

  /// Id akun yang sedang login; 'guest' bila belum ada (hanya disimpan lokal).
  String get currentUid {
    try {
      return _client.auth.currentUser?.id ?? 'guest';
    } catch (_) {
      return 'guest'; // Supabase belum diinisialisasi (mis. di unit test)
    }
  }

  GameProgress? peekLocal(String uid) => _box.get(uid);

  /// Baca progres lokal. Jika belum ada, pindahkan statistik lama dari
  /// SharedPreferences (versi sebelumnya) sekali saja, supaya pemain yang
  /// sudah punya skor tidak mulai dari nol.
  Future<GameProgress> loadLocal(String uid) async {
    final existing = _box.get(uid);
    if (existing != null) return existing;

    final p = await SharedPreferences.getInstance();
    var seeded = GameProgress(userId: uid);
    if (!(p.getBool(_legacyDoneKey) ?? false)) {
      final played = p.getInt('brick_played') ?? 0;
      if (played > 0) {
        seeded = GameProgress(
          userId: uid,
          played: played,
          bricks: p.getInt('brick_bricks') ?? 0,
          score: p.getInt('brick_score') ?? 0,
          best: p.getInt('brick_best') ?? 0,
        );
      }
      // Statistik lama bersifat per perangkat; hanya akun pertama yang
      // membukanya yang mewarisinya.
      await p.setBool(_legacyDoneKey, true);
    }
    await _box.put(uid, seeded);
    return seeded;
  }

  Future<void> saveLocal(GameProgress p) => _box.put(p.userId, p);

  Future<GameProgress?> fetchRemote(String uid) async {
    if (uid == 'guest') return null;
    final row =
        await _client.from(_table).select().eq('user_id', uid).maybeSingle();
    if (row == null) return null;
    final session = row['session'];
    return GameProgress(
      userId: uid,
      played: (row['played'] as num?)?.toInt() ?? 0,
      bricks: (row['bricks'] as num?)?.toInt() ?? 0,
      score: (row['score'] as num?)?.toInt() ?? 0,
      best: (row['best'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.parse(row['updated_at'] as String).millisecondsSinceEpoch,
      session: session == null ? null : jsonEncode(session),
    );
  }

  Future<void> pushRemote(GameProgress p) async {
    if (p.userId == 'guest') return;
    await _client.from(_table).upsert(
          p.toRemote(p.session == null ? null : jsonDecode(p.session!)),
          onConflict: 'user_id',
        );
  }
}

final gameProgressRepositoryProvider =
    Provider<GameProgressRepository>((ref) => GameProgressRepository());
