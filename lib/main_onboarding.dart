import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/router/route_names.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/views/onboarding_view.dart';
import 'l10n/l10n.dart';

/// Entry point khusus untuk mencoba layar onboarding saja, tanpa Supabase,
/// login, atau kunci biometrik.
/// Jalankan: flutter run -t lib/main_onboarding.dart
void main() {
  WidgetsFlutterBinding.ensureInitialized(); // google_fonts butuh binding
  runApp(MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.current,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      initialLocation: RouteNames.welcome,
      routes: [
        GoRoute(path: RouteNames.welcome, builder: (_, __) => const OnboardingView()),
        // Tujuan tombol "Get Started" di app asli adalah halaman login.
        GoRoute(
          path: RouteNames.login,
          builder: (_, __) => const Scaffold(body: Center(child: Text('→ Login'))),
        ),
      ],
    ),
  ));
}
