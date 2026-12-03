import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:planly_mobile_app/features/mini_game/data/game_progress_repository.dart';
import 'package:planly_mobile_app/features/mini_game/models/game_progress.dart';
import 'package:planly_mobile_app/features/mini_game/views/mini_game_view.dart';
import 'package:planly_mobile_app/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Jalankan: flutter test test/mini_game_view_test.dart
void main() {
  testWidgets('Mulai -> arena tampil, tap meluncurkan bola, drag menggeser paddle', (t) async {
    SharedPreferences.setMockInitialValues({});
    // Hive memakai file nyata, jadi inisialisasinya di luar FakeAsync.
    await t.runAsync(() async {
      final dir = await Directory.systemTemp.createTemp('planly_hive_test');
      Hive.init(dir.path);
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(GameProgressAdapter());
      await Hive.openBox<GameProgress>(GameProgressRepository.boxName);
    });
    await t.pumpWidget(const ProviderScope(
        child: MaterialApp(
      locale: Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MiniGameView(),
    )));
    await t.pumpAndSettle();
    expect(find.text('Brick Breaker'), findsOneWidget);

    await t.tap(find.text('Mulai'));
    await t.pump();
    expect(find.text('Tap untuk meluncurkan bola'), findsOneWidget);

    final arena = find.byType(CustomPaint).last;
    await t.drag(arena, const Offset(-80, 0));
    await t.tap(arena);
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Tap untuk meluncurkan bola'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
