import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Kartu putih radius 24 dengan bayangan hampir datar.
/// Jika [onTap] diberikan, kartu mengecil sedikit (0.97) saat ditekan.
class AppCard extends StatefulWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.color,
    this.radius = AppRadius.card,
    this.gradient,
    this.shadows = AppShadows.card,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double radius;
  final Gradient? gradient;
  final List<BoxShadow> shadows;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.gradient == null ? (widget.color ?? AppColors.surface) : null,
        gradient: widget.gradient,
        borderRadius: BorderRadius.circular(widget.radius),
        boxShadow: widget.shadows,
      ),
      child: widget.child,
    );
    if (widget.onTap == null) return box;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: box,
      ),
    );
  }
}// App Card Widget Placeholder
