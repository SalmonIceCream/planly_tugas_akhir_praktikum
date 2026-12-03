import 'dart:convert';
import 'dart:math' as math;

class Brick {
  Brick(this.left, this.top, this.row);
  final double left;
  final double top;
  final int row; // 0 = baris paling atas (menentukan warna)
  bool alive = true;
}

/// Keadaan permainan yang sedang berjalan, cukup untuk melanjutkannya nanti:
/// skor, nyawa, level, posisi paddle, dan bata mana yang masih utuh.
/// Posisi bola tidak disimpan; saat dilanjutkan bola menempel di paddle.
class GameSnapshot {
  const GameSnapshot({
    required this.score,
    required this.broken,
    required this.lives,
    required this.level,
    required this.paddleX,
    required this.bricks,
  });

  final int score;
  final int broken;
  final int lives;
  final int level;
  final double paddleX;
  final String bricks; // satu karakter per bata: '1' utuh, '0' sudah pecah

  Map<String, dynamic> toJson() => {
    'score': score,
    'broken': broken,
    'lives': lives,
    'level': level,
    'paddle_x': paddleX,
    'bricks': bricks,
  };

  String encode() => jsonEncode(toJson());

  /// Null jika data rusak / tidak cocok dengan arena saat ini, supaya
  /// pemain tidak pernah terjebak di sesi yang tidak bisa dimainkan.
  static GameSnapshot? fromJson(Object? raw) {
    try {
      final m = raw is String ? jsonDecode(raw) : raw;
      if (m is! Map) return null;
      final bricks = m['bricks'];
      final lives = (m['lives'] as num).toInt();
      if (bricks is! String ||
          bricks.length != BrickBreaker.rows * BrickBreaker.cols ||
          !bricks.contains('1') ||
          lives < 1 ||
          lives > 3) {
        return null;
      }
      return GameSnapshot(
        score: (m['score'] as num).toInt(),
        broken: (m['broken'] as num).toInt(),
        lives: lives,
        level: math.max(1, (m['level'] as num).toInt()),
        paddleX: (m['paddle_x'] as num).toDouble().clamp(0.0, 1.0),
        bricks: bricks,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Logika Brick Breaker tanpa Flutter, supaya bisa diuji.
/// Satuan: lebar arena = 1.0, tinggi = [height]; y bertambah ke bawah.
class BrickBreaker {
  BrickBreaker() {
    _buildBricks();
    _resetBall();
  }

  /// Lanjutkan sesi yang tersimpan. Bola dikembalikan ke paddle.
  BrickBreaker.fromSnapshot(GameSnapshot s) {
    _buildBricks();
    for (var i = 0; i < bricks.length; i++) {
      bricks[i].alive = s.bricks[i] == '1';
    }
    score = s.score;
    broken = s.broken;
    lives = s.lives;
    level = s.level;
    paddleX = s.paddleX.clamp(paddleW / 2, 1 - paddleW / 2);
    _resetBall();
  }

  GameSnapshot snapshot() => GameSnapshot(
    score: score,
    broken: broken,
    lives: lives,
    level: level,
    paddleX: paddleX,
    bricks: bricks.map((b) => b.alive ? '1' : '0').join(),
  );

  static const height = 1.4;
  static const rows = 5;
  static const cols = 6;
  static const brickW = 1 / cols;
  static const brickH = 0.055;
  static const bricksTop = 0.14;
  static const ballR = 0.018;
  static const paddleW = 0.24;
  static const paddleH = 0.03;
  static const paddleY = height - 0.12; // sisi atas paddle
  static const pointsPerBrick = 10;
  static const _baseSpeed = 0.95; // satuan arena per detik
  static const _maxBounce = math.pi / 3; // 60 derajat dari vertikal

  final bricks = <Brick>[];
  double paddleX = 0.5; // titik tengah paddle
  double ballX = 0;
  double ballY = 0;
  double vx = 0;
  double vy = 0;
  bool launched = false; // false = bola menempel di paddle
  int score = 0;
  int broken = 0;
  int lives = 3;
  int level = 1;

  bool get gameOver => lives <= 0;
  double get speed => _baseSpeed * math.min(1 + (level - 1) * 0.12, 1.8);

  void _buildBricks() {
    bricks
      ..clear()
      ..addAll([
        for (var r = 0; r < rows; r++)
          for (var c = 0; c < cols; c++) Brick(c * brickW, bricksTop + r * brickH, r),
      ]);
  }

  void _resetBall() {
    launched = false;
    vx = 0;
    vy = 0;
    ballX = paddleX;
    ballY = paddleY - ballR;
  }

  void movePaddle(double dx) {
    paddleX = (paddleX + dx).clamp(paddleW / 2, 1 - paddleW / 2);
    if (!launched) ballX = paddleX;
  }

  /// Luncurkan bola ke atas, sedikit miring supaya tidak bolak-balik lurus.
  void launch({math.Random? random}) {
    if (launched || gameOver) return;
    final a = ((random ?? math.Random()).nextDouble() - 0.5) * 0.8;
    vx = speed * math.sin(a);
    vy = -speed * math.cos(a);
    launched = true;
  }

  /// Majukan simulasi [dt] detik. Mengembalikan jumlah bata yang pecah.
  int step(double dt) {
    if (!launched || gameOver) return 0;
    // Langkah kecil supaya bola tidak menembus bata saat frame lambat.
    final n = (speed * dt / (ballR * 0.5)).ceil().clamp(1, 60);
    var hits = 0;
    for (var i = 0; i < n && launched; i++) {
      hits += _substep(dt / n);
    }
    return hits;
  }

  int _substep(double dt) {
    ballX += vx * dt;
    ballY += vy * dt;

    // Dinding kiri, kanan, atas.
    if (ballX < ballR) {
      ballX = ballR;
      vx = vx.abs();
    } else if (ballX > 1 - ballR) {
      ballX = 1 - ballR;
      vx = -vx.abs();
    }
    if (ballY < ballR) {
      ballY = ballR;
      vy = vy.abs();
    }

    // Jatuh ke bawah: kehilangan satu nyawa.
    if (ballY - ballR > height) {
      lives--;
      _resetBall();
      return 0;
    }

    // Paddle: sudut pantul ditentukan titik kena (tengah = lurus, tepi = miring).
    if (vy > 0 &&
        ballY + ballR >= paddleY &&
        ballY - ballR <= paddleY + paddleH &&
        (ballX - paddleX).abs() <= paddleW / 2 + ballR) {
      final a = ((ballX - paddleX) / (paddleW / 2)).clamp(-1.0, 1.0) * _maxBounce;
      vx = speed * math.sin(a);
      vy = -speed * math.cos(a);
      ballY = paddleY - ballR;
    }

    // Bata: paling banyak satu per langkah.
    for (final b in bricks) {
      if (!b.alive) continue;
      final dx = ballX - ballX.clamp(b.left, b.left + brickW);
      final dy = ballY - ballY.clamp(b.top, b.top + brickH);
      if (dx * dx + dy * dy > ballR * ballR) continue;
      b.alive = false;
      broken++;
      score += pointsPerBrick;
      if (dx.abs() > dy.abs()) {
        vx = dx > 0 ? vx.abs() : -vx.abs();
      } else {
        // dy == 0 berarti pusat bola sudah di dalam bata: balik arah vertikal.
        vy = dy == 0 ? -vy : (dy > 0 ? vy.abs() : -vy.abs());
      }
      if (bricks.every((x) => !x.alive)) {
        level++;
        _buildBricks();
        _resetBall();
      }
      return 1;
    }
    return 0;
  }
}
