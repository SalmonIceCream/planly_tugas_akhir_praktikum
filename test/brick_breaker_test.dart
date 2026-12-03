import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:planly_mobile_app/features/mini_game/models/brick_breaker.dart';

// Jalankan: flutter test test/brick_breaker_test.dart
void main() {
  const dt = 1 / 60;

  test('awal: semua bata hidup, bola menempel dan ikut paddle', () {
    final g = BrickBreaker();
    expect(g.bricks.length, BrickBreaker.rows * BrickBreaker.cols);
    expect(g.step(dt), 0); // belum diluncurkan: tidak bergerak
    g.movePaddle(-5); // ditahan di tepi arena
    expect(g.paddleX, BrickBreaker.paddleW / 2);
    expect(g.ballX, g.paddleX);
  });

  test('bola memecahkan bata, menambah skor, dan memantul', () {
    final g = BrickBreaker()..launch(random: Random(1));
    var hits = 0;
    for (var i = 0; i < 600 && hits == 0; i++) {
      hits = g.step(dt);
    }
    expect(hits, 1);
    expect(g.score, BrickBreaker.pointsPerBrick);
    expect(g.bricks.where((b) => !b.alive).length, 1);
    expect(g.vy, greaterThan(0)); // kena dari bawah: berbalik turun
  });

  test('paddle memantulkan bola ke atas', () {
    final g = BrickBreaker()..launch(random: Random(1));
    g
      ..ballX = g.paddleX + 0.05
      ..ballY = BrickBreaker.paddleY - 0.05
      ..vx = 0
      ..vy = g.speed;
    for (var i = 0; i < 10; i++) {
      g.step(dt);
    }
    expect(g.vy, lessThan(0));
    expect(g.vx, greaterThan(0)); // kena di kanan tengah: miring ke kanan
    expect(g.lives, 3);
  });

  test('bola jatuh mengurangi nyawa; tiga kali berarti game over', () {
    final g = BrickBreaker();
    for (var life = 3; life > 0; life--) {
      g.launch(random: Random(1));
      g
        ..ballX = 0.9
        ..ballY = BrickBreaker.height - 0.01
        ..vx = 0
        ..vy = g.speed;
      g.paddleX = 0.2; // paddle jauh dari bola
      for (var i = 0; i < 30 && g.launched; i++) {
        g.step(dt);
      }
      expect(g.lives, life - 1);
      expect(g.launched, isFalse);
    }
    expect(g.gameOver, isTrue);
    g.launch();
    expect(g.launched, isFalse); // tidak bisa main lagi setelah game over
  });

  test('semua bata pecah: naik level, bata baru, bola lebih cepat', () {
    final g = BrickBreaker()..launch(random: Random(1));
    final before = g.speed;
    for (final b in g.bricks.skip(1)) {
      b.alive = false;
    }
    final last = g.bricks.first;
    g
      ..ballX = last.left + BrickBreaker.brickW / 2
      ..ballY = last.top + BrickBreaker.brickH + 0.03
      ..vx = 0
      ..vy = -g.speed;
    for (var i = 0; i < 30 && g.level == 1; i++) {
      g.step(dt);
    }
    expect(g.level, 2);
    expect(g.bricks.every((b) => b.alive), isTrue);
    expect(g.launched, isFalse);
    expect(g.speed, greaterThan(before));
  });

  test('simulasi panjang: bola tidak pernah keluar arena', () {
    final g = BrickBreaker();
    final rnd = Random(7);
    for (var i = 0; i < 20000 && !g.gameOver; i++) {
      if (!g.launched) g.launch(random: rnd);
      g.movePaddle((g.ballX - g.paddleX) * 0.5); // paddle mengejar bola
      g.step(i % 50 == 0 ? 1 / 30 : dt);
      expect(g.ballX, inInclusiveRange(0, 1));
      expect(g.ballY, greaterThanOrEqualTo(0));
    }
    expect(g.score, greaterThan(0));
  });

  group('snapshot (simpan & lanjutkan)', () {
    test('snapshot -> JSON -> restore mengembalikan keadaan yang sama', () {
      final g = BrickBreaker();
      g.bricks[0].alive = false;
      g.bricks[7].alive = false;
      g
        ..score = 20
        ..broken = 2
        ..lives = 2
        ..level = 3
        ..movePaddle(0.1);

      final snap = GameSnapshot.fromJson(g.snapshot().encode())!;
      final r = BrickBreaker.fromSnapshot(snap);

      expect(r.score, 20);
      expect(r.broken, 2);
      expect(r.lives, 2);
      expect(r.level, 3);
      expect(r.paddleX, closeTo(g.paddleX, 1e-9));
      expect(r.bricks.where((b) => !b.alive).length, 2);
      expect(r.bricks[0].alive, isFalse);
      expect(r.bricks[7].alive, isFalse);
      expect(r.launched, isFalse); // bola menempel di paddle saat dilanjutkan
    });

    test('data rusak atau tidak cocok ditolak (tidak crash)', () {
      expect(GameSnapshot.fromJson('bukan json'), isNull);
      expect(GameSnapshot.fromJson({'bricks': '101'}), isNull); // panjang salah
      final g = BrickBreaker();
      final allDead = g.snapshot().toJson()..['bricks'] = '0' * g.bricks.length;
      expect(GameSnapshot.fromJson(allDead), isNull); // tidak ada bata tersisa
      final noLives = g.snapshot().toJson()..['lives'] = 0;
      expect(GameSnapshot.fromJson(noLives), isNull);
    });
  });
}
