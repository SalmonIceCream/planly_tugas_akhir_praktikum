import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planly_mobile_app/features/ai_assistant/data/ai_repository.dart';
import 'package:planly_mobile_app/features/ideas/controllers/ideas_controller.dart';
import 'package:planly_mobile_app/features/ideas/models/shake_detector.dart';

class _FakeAi extends AiRepository {
  _FakeAi(this.fail) : super(const FlutterSecureStorage());
  final bool fail;

  @override
  Future<bool> hasKey() async => true;

  @override
  Future<Map<String, dynamic>> json(
      {required String system, required String prompt, double temperature = 0.7}) async {
    if (fail) throw AiException('kuota habis');
    return {'title': 'Ide AI', 'content_type': 'reel', 'funnel_stage': 'conversion'};
  }
}

// Jalankan: flutter test test/ideas_controller_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ada key: ide dari AI; AI gagal: jatuh ke ide bawaan + alasannya', () async {
    for (final fail in [false, true]) {
      final c = ProviderContainer(
          overrides: [aiRepositoryProvider.overrideWithValue(_FakeAi(fail))]);
      addTearDown(c.dispose);
      c.listen(ideasControllerProvider, (_, __) {});
      final n = c.read(ideasControllerProvider.notifier);
      await n.generate(null, IdeaAngle.viral);
      final idea = c.read(ideasControllerProvider).value!;
      expect(idea.fromAi, !fail);
      expect(n.aiError, fail ? 'kuota habis' : isNull);
      if (!fail) expect(idea.title, 'Ide AI');
    }
  });

  test('kosong sebelum diguncang, lalu satu ide baru per guncangan', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    c.listen(ideasControllerProvider, (_, __) {}); // tahan provider autoDispose
    expect(c.read(ideasControllerProvider).value, isNull);

    // 25 guncangan pada bank berisi 10: tidak berulang sampai habis, dan
    // tidak pernah sama dengan ide sebelumnya.
    final titles = <String>[];
    for (var i = 0; i < 25; i++) {
      await c.read(ideasControllerProvider.notifier).generate(null, IdeaAngle.viral);
      titles.add(c.read(ideasControllerProvider).value!.title);
    }
    expect(titles.take(10).toSet().length, 10);
    expect(titles.skip(10).take(10).toSet().length, 10);
    for (var i = 1; i < titles.length; i++) {
      expect(titles[i], isNot(titles[i - 1]));
    }
  });
}
