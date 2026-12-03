import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/constants/env.dart';
import 'core/services/notification_service.dart';
import 'core/theme/theme_controller.dart';
import 'features/mini_game/data/game_progress_repository.dart';
import 'features/onboarding/onboarding_flag.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Muat API key dari file .env (tidak di-hardcode)
  await dotenv.load(fileName: '.env');

  // 2. Inisialisasi Supabase.
  //    Session (JWT) otomatis disimpan di perangkat dan dipulihkan saat app
  //    dibuka lagi -> memenuhi syarat "persistent session".
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
  );

  // 3. Siapkan plugin notifikasi lokal (izin diminta setelah login).
  await NotificationService.instance.init();

  // 4. Pilihan mode gelap dari sesi sebelumnya.
  await ThemeController.load();

  // 4b. Local database (Hive) untuk progres game.
  await GameProgressRepository.initLocal();

  // 5. Sudah pernah melihat onboarding? Dibaca redirect router secara sinkron.
  await OnboardingFlag.load();

  runApp(const ProviderScope(child: PlanlyApp()));
}