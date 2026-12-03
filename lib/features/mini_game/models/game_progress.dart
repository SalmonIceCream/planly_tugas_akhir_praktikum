import 'dart:math' as math;

import 'package:hive/hive.dart';

part 'game_progress.g.dart';

/// Progres Brick Breaker satu pengguna: statistik kumulatif + sesi yang
/// sedang berjalan (jika ada). Disimpan di Hive (Modul 6), satu entri per
/// akun (key = user id), dan disinkronkan ke tabel Supabase `game_progress`.
@HiveType(typeId: 1)
class GameProgress extends HiveObject {
  GameProgress({
    required this.userId,
    this.played = 0,
    this.bricks = 0,
    this.score = 0,
    this.best = 0,
    int? updatedAt,
    this.session,
  }) : updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  @HiveField(0)
  final String userId;
  @HiveField(1)
  final int played;
  @HiveField(2)
  final int bricks; // total bata yang pecah
  @HiveField(3)
  final int score; // total poin dari semua permainan
  @HiveField(4)
  final int best; // skor satu permainan terbaik
  @HiveField(5)
  final int updatedAt; // epoch ms; penentu sesi mana yang lebih baru saat sinkron
  @HiveField(6)
  final String? session; // JSON GameSnapshot, null = tidak ada sesi tersimpan

  bool get isEmpty => played == 0 && bricks == 0 && score == 0 && session == null;

  /// Statistik hanya naik, jadi menggabungkan dua perangkat cukup dengan
  /// mengambil nilai terbesar. Sesi diambil dari sisi yang lebih baru
  /// (sisi yang lebih baru dengan sesi null = permainannya sudah selesai).
  static GameProgress merge(GameProgress a, GameProgress? b) {
    if (b == null) return a;
    final newer = a.updatedAt >= b.updatedAt ? a : b;
    return GameProgress(
      userId: a.userId,
      played: math.max(a.played, b.played),
      bricks: math.max(a.bricks, b.bricks),
      score: math.max(a.score, b.score),
      best: math.max(a.best, b.best),
      updatedAt: newer.updatedAt,
      session: newer.session,
    );
  }

  bool sameContentAs(GameProgress o) =>
      played == o.played &&
      bricks == o.bricks &&
      score == o.score &&
      best == o.best &&
      session == o.session;

  /// Baris untuk tabel Supabase `game_progress`.
  Map<String, dynamic> toRemote(Object? sessionJson) => {
    'user_id': userId,
    'played': played,
    'bricks': bricks,
    'score': score,
    'best': best,
    'session': sessionJson,
    'updated_at':
        DateTime.fromMillisecondsSinceEpoch(updatedAt, isUtc: true).toIso8601String(),
  };
}
