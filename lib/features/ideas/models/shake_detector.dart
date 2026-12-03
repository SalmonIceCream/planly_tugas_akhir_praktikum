import 'dart:math' as math;

/// Sudut kreatif yang dipilih dari CARA ponsel diguncang.
enum IdeaAngle {
  viral('Viral trend', 'mengikuti tren yang sedang ramai dan mudah ditiru'),
  educational('Educational', 'edukatif: tips, fakta, atau how-to singkat'),
  interactive('Interactive', 'mengajak interaksi: polling, Q&A, tantangan'),
  behindTheScenes('Behind the scenes', 'di balik layar, cerita tim, dan proses');

  const IdeaAngle(this.label, this.brief);
  final String label;
  final String brief;
}

/// Mendeteksi guncangan dari accelerometer (tanpa gravitasi) dan memilih
/// [IdeaAngle] dari arah guncangan + putaran gyroscope.
///  - kiri/kanan (sumbu X) -> viral, atas/bawah (Y) -> educational,
///    maju/mundur (Z) -> interactive, memutar pergelangan (gyro Z) -> behind the scenes.
///
/// KALIBRASI: sensor tiap ponsel berbeda. Naikkan [threshold] jika terlalu
/// sensitif (terpicu saat berjalan), turunkan jika harus mengguncang keras.
/// ponytail: ambang tetap; jadikan pengaturan jika perlu per perangkat.
class ShakeDetector {
  ShakeDetector({
    this.threshold = 14, // m/s^2, percepatan linear satu hentakan
    this.jerksNeeded = 3, // jumlah hentakan dalam [windowMs]
    this.windowMs = 800,
    this.cooldownMs = 2000,
    this.twistThreshold = 4, // rad/s, putaran yang dianggap "memutar"
  });

  final double threshold;
  final int jerksNeeded;
  final int windowMs;
  final int cooldownMs;
  final double twistThreshold;

  final _jerks = <(int, double, double, double)>[]; // (ms, |x|, |y|, |z|)
  final _twists = <(int, double)>[]; // (ms, |gyro z|)
  int _cooldownUntil = 0;

  /// Sampel gyroscope (rad/s) sumbu Z.
  void feedGyro(int ms, double z) {
    _twists.add((ms, z.abs()));
    _twists.removeWhere((e) => ms - e.$1 > windowMs);
  }

  /// Sampel accelerometer linear. Mengembalikan sudut jika guncangan terdeteksi.
  IdeaAngle? feed(int ms, double x, double y, double z) {
    final mag = math.sqrt(x * x + y * y + z * z);
    // Jarak minimal 80 ms antar hentakan supaya satu hentakan tidak dihitung dua kali.
    if (mag >= threshold && (_jerks.isEmpty || ms - _jerks.last.$1 >= 80)) {
      _jerks.add((ms, x.abs(), y.abs(), z.abs()));
    }
    _jerks.removeWhere((e) => ms - e.$1 > windowMs);

    if (_jerks.length < jerksNeeded || ms < _cooldownUntil) return null;

    final sx = _jerks.fold<double>(0, (a, e) => a + e.$2);
    final sy = _jerks.fold<double>(0, (a, e) => a + e.$3);
    final sz = _jerks.fold<double>(0, (a, e) => a + e.$4);
    final twist = _twists.fold<double>(0, (a, e) => math.max(a, e.$2));

    _jerks.clear();
    _twists.clear();
    _cooldownUntil = ms + cooldownMs;

    if (twist >= twistThreshold) return IdeaAngle.behindTheScenes;
    if (sx >= sy && sx >= sz) return IdeaAngle.viral;
    if (sy >= sz) return IdeaAngle.educational;
    return IdeaAngle.interactive;
  }
}