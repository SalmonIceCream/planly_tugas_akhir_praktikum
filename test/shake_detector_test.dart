import 'package:planly_mobile_app/features/ideas/models/shake_detector.dart';
import 'package:flutter_test/flutter_test.dart';

// Jalankan: flutter test test/shake_detector_test.dart
void main() {
  IdeaAngle? shake(ShakeDetector d, double x, double y, double z,
      {int start = 0, int n = 3, int gap = 150}) {
    IdeaAngle? r;
    for (var i = 0; i < n; i++) {
      r = d.feed(start + i * gap, x, y, z) ?? r;
    }
    return r;
  }

  test('tiga hentakan kuat memicu, arah menentukan sudut', () {
    expect(shake(ShakeDetector(), 20, 1, 1), IdeaAngle.viral);
    expect(shake(ShakeDetector(), 1, 20, 1), IdeaAngle.educational);
    expect(shake(ShakeDetector(), 1, 1, 20), IdeaAngle.interactive);
  });

  test('gerakan lemah atau terlalu lambat tidak memicu', () {
    expect(shake(ShakeDetector(), 5, 5, 5), isNull); // di bawah ambang
    expect(shake(ShakeDetector(), 20, 0, 0, gap: 500), isNull); // di luar jendela
    expect(shake(ShakeDetector(), 20, 0, 0, n: 2), isNull); // kurang hentakan
  });

  test('putaran gyroscope memilih behind the scenes', () {
    final d = ShakeDetector()..feedGyro(100, 6);
    expect(shake(d, 20, 0, 0), IdeaAngle.behindTheScenes);
  });

  test('cooldown mencegah pemicu ganda', () {
    final d = ShakeDetector();
    expect(shake(d, 20, 0, 0), isNotNull);
    expect(shake(d, 20, 0, 0, start: 600), isNull); // masih cooldown
    expect(shake(d, 20, 0, 0, start: 3000), isNotNull);
  });
}