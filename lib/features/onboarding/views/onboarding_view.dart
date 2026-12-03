import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/glow_orb.dart';
import '../onboarding_flag.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  Future<void> _start(BuildContext context) async {
    await OnboardingFlag.markSeen();
    if (context.mounted) context.go(RouteNames.login);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const GlowOrb(size: 120, sparkle: true, breathing: true),
              const SizedBox(height: 48),
              Text(
                'Plan campaigns that perform.',
                style: text.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Rencanakan kampanye, susun ide konten, dan analisis performa sosial media kamu dalam satu tempat.',
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              InkButton(
                label: 'Get Started',
                onPressed: () => _start(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
