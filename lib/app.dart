import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'core/router/app_router.dart';
import 'features/auth/views/biometric_gate.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'l10n/l10n.dart';

class PlanlyApp extends ConsumerWidget {
  const PlanlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Banyak widget membaca AppColors langsung (bukan lewat Theme), jadi saat
    // mode berganti seluruh pohon widget dibangun ulang tanpa membuang state.
    ref.listen(darkModeProvider, (_, __) {
      void rebuild(Element e) {
        e.markNeedsBuild();
        e.visitChildren(rebuild);
      }

      (context as Element).visitChildren(rebuild);
    });
    ref.watch(darkModeProvider);
    return MaterialApp.router(
      title: 'Planly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      routerConfig: ref.watch(routerProvider),
      // Bahasa mengikuti perangkat; yang belum didukung jatuh ke Inggris.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        // Format tanggal/angka (DateFormat, NumberFormat) ikut bahasa app.
        Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
        // Layar kunci biometrik menutup seluruh app bila diaktifkan.
        return BiometricGate(child: child!);
      },
    );
  }
}