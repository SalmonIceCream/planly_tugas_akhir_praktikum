import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Latar hero: tiga radial gradient oranye/coral/blush yang menumpuk, lalu
/// memudar ke warna kanvas di bagian bawah. Organik, tanpa tepi keras.
/// Prefer gradien ketimbang blur supaya ringan.
class HeroMesh extends StatelessWidget {
  const HeroMesh({super.key, required this.height, this.child});

  final double height;
  final Widget? child;

  static Widget _blob(Alignment c, double r, Color color, double a) => Positioned.fill(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: c,
          radius: r,
          colors: [color.withValues(alpha: a), color.withValues(alpha: 0)],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            _blob(const Alignment(-0.7, -0.9), 1.15, AppColors.primary, 0.95),
            _blob(const Alignment(0.9, -0.5), 1.0, AppColors.coral, 0.8),
            _blob(const Alignment(0.0, 0.3), 1.2, AppColors.blush, 0.7),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.background.withValues(alpha: 0), AppColors.background],
                    stops: const [0.55, 1],
                  ),
                ),
              ),
            ),
            if (child != null) Positioned.fill(child: child!),
          ],
        ),
      ),
    );
  }
}