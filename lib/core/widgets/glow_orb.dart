import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';

/// Orb khas Planly: bola gradien oranye dengan halo lavender/peach.
/// [breathing] hanya dipakai di Login, loading AI, dan empty state;
/// otomatis mati jika pengguna mengaktifkan "kurangi animasi".
class GlowOrb extends StatefulWidget {
  const GlowOrb({super.key, this.size = 160, this.sparkle = false, this.breathing = false});

  final double size;
  final bool sparkle; // ikon ✦ untuk momen AI
  final bool breathing;

  @override
  State<GlowOrb> createState() => _GlowOrbState();
}

class _GlowOrbState extends State<GlowOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.breathing && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (!animate) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = AppGradients.of(context);
    final s = widget.size;
    // RepaintBoundary DI DALAM ScaleTransition: orb digambar sekali, lalu hanya
    // di-scale oleh compositor (sebelumnya digambar ulang tiap frame).
    final orb = RepaintBoundary(child: SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -s / 2,
            top: -s / 2,
            width: s * 2,
            height: s * 2,
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: g.orbHalo),
            ),
          ),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: g.glowOrb,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: s * 0.25,
                  offset: Offset(0, s * 0.08),
                ),
              ],
            ),
            child: widget.sparkle
                ? Icon(Icons.auto_awesome_rounded,
                color: Colors.white.withValues(alpha: 0.9), size: s * 0.32)
                : null,
          ),
        ],
      ),
    ));
    return ScaleTransition(
      scale: Tween(begin: 1.0, end: 1.05)
          .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: orb,
    );
  }
}