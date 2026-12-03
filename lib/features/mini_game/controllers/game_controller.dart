import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/controllers/profile_controller.dart';
import '../data/game_progress_repository.dart';
import '../models/brick_breaker.dart';
import '../models/game_progress.dart';

/// Statistik permainan + sesi yang bisa dilanjutkan.
/// Sumber utama: Hive di perangkat (per akun); dicadangkan ke Supabase.
class GameStats {
  const GameStats({
    this.played = 0,
    this.bricks = 0,
    this.score = 0,
    this.best = 0,
    this.session,
  });
  final int played;
  final int bricks; // total bata yang pecah
  final int score; // total poin dari semua permainan
  final int best; // skor satu permainan terbaik
  final GameSnapshot? session; // permainan yang belum selesai, jika ada
}

class GameStatsNotifier extends AsyncNotifier<GameStats> {
  late String _uid;
  late GameProgressRepository _repo;
  int _gen = 0; // naik tiap build(), supaya hasil sinkron lama diabaikan
  bool _disposed = false;

  static GameStats _toStats(GameProgress p) => GameStats(
    played: p.played,
    bricks: p.bricks,
    score: p.score,
    best: p.best,
    session: p.session == null ? null : GameSnapshot.fromJson(p.session),
  );

  // Dibangun ulang saat akun berganti, sehingga tiap akun punya progresnya sendiri.
  @override
  Future<GameStats> build() async {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    _repo = ref.read(gameProgressRepositoryProvider);
    final gen = ++_gen;
    _uid = ref.watch(currentUserProvider.select((u) => u.valueOrNull?.id)) ??
        _repo.currentUid;

    final local = await _repo.loadLocal(_uid);
    // Tampilkan data lokal dulu; sinkron ke server jalan di belakang.
    unawaited(_sync(local, gen));
    return _toStats(local);
  }

  Future<void> _sync(GameProgress local, int gen) async {
    try {
      final remote = await _repo.fetchRemote(local.userId);
      if (_disposed || gen != _gen) return;
      // Pemain mungkin sudah bermain selama menunggu server; pakai yang terbaru.
      final current = _repo.peekLocal(local.userId) ?? local;
      final merged = GameProgress.merge(current, remote);
      await _repo.saveLocal(merged);
      if (_disposed || gen != _gen) return;
      state = AsyncData(_toStats(merged));
      final needsPush = remote == null ? !merged.isEmpty : !merged.sameContentAs(remote);
      if (needsPush) await _repo.pushRemote(merged);
    } catch (_) {
      // Offline / tabel belum dibuat: data lokal tetap jadi sumber kebenaran.
    }
  }

  Future<void> _persist(GameStats s, {required bool remote}) async {
    final p = GameProgress(
      userId: _uid,
      played: s.played,
      bricks: s.bricks,
      score: s.score,
      best: s.best,
      session: s.session?.encode(),
    );
    await _repo.saveLocal(p);
    if (!_disposed && remote) {
      unawaited(_repo.pushRemote(p).then((_) {}, onError: (_) {}));
    }
  }

  /// Catat hasil satu permainan (sekaligus menghapus sesi tersimpan).
  Future<void> record({required int score, required int bricks}) async {
    final old = state.valueOrNull ?? const GameStats();
    final next = GameStats(
      played: old.played + 1,
      bricks: old.bricks + bricks,
      score: old.score + score,
      best: max(old.best, score),
    );
    if (!_disposed) {
      state = AsyncData(next);
    }
    await _persist(next, remote: true);
  }

  /// Simpan permainan yang sedang berjalan. [remote] false = hanya di perangkat
  /// (dipakai saat sering menyimpan, mis. tiap bata pecah).
  Future<void> saveSession(GameSnapshot s, {bool remote = true}) async {
    final old = state.valueOrNull ?? const GameStats();
    final next = GameStats(
      played: old.played,
      bricks: old.bricks,
      score: old.score,
      best: old.best,
      session: s,
    );
    if (!_disposed) {
      state = AsyncData(next);
    }
    await _persist(next, remote: remote);
  }

  Future<void> clearSession() async {
    final old = state.valueOrNull;
    if (old == null || old.session == null) return;
    final next = GameStats(
      played: old.played,
      bricks: old.bricks,
      score: old.score,
      best: old.best,
    );
    if (!_disposed) {
      state = AsyncData(next);
    }
    await _persist(next, remote: true);
  }
}

final gameStatsProvider =
AsyncNotifierProvider<GameStatsNotifier, GameStats>(GameStatsNotifier.new);

enum GamePhase { idle, playing, finished }

class GameState {
  const GameState({
    this.phase = GamePhase.idle,
    this.score = 0,
    this.bricks = 0,
    this.level = 1,
    this.resume,
  });

  final GamePhase phase;
  // Hasil akhir; hanya terisi saat [GamePhase.finished]. Selama bermain,
  // keadaan per frame dipegang BrickBreaker di view.
  final int score;
  final int bricks;
  final int level;
  // Sesi yang dilanjutkan; hanya terisi saat [GamePhase.playing].
  final GameSnapshot? resume;
}

/// autoDispose: keluar dari halaman game mereset fase (progres sendiri
/// aman karena disimpan di [GameStatsNotifier]).
class GameController extends AutoDisposeNotifier<GameState> {
  @override
  GameState build() => const GameState();

  /// Tanpa [resume] = permainan baru (sesi tersimpan dibuang).
  void start({GameSnapshot? resume}) {
    if (resume == null) {
      unawaited(ref.read(gameStatsProvider.notifier).clearSession());
    }
    state = GameState(phase: GamePhase.playing, resume: resume);
  }

  Future<void> finish({required int score, required int bricks, required int level}) async {
    if (state.phase != GamePhase.playing) return;
    state = GameState(phase: GamePhase.finished, score: score, bricks: bricks, level: level);
    await ref.read(gameStatsProvider.notifier).record(score: score, bricks: bricks);
  }
}

final gameControllerProvider =
NotifierProvider.autoDispose<GameController, GameState>(GameController.new);
