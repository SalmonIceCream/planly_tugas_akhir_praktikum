import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_text_styles.dart';
import 'app_card.dart';

/// Bar progres tipis (6px) berisi gradien oranye; tumbuh dari 0 saat pertama tampil.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.height = 6});

  final double value; // 0..1
  final double height;

  @override
  Widget build(BuildContext context) {
    final fill = AppGradients.of(context).ctaButton;
    final instant = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.clamp(0.0, 1.0).toDouble()),
      duration: instant ? Duration.zero : const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(
          children: [
            Container(height: height, color: AppColors.surfaceMuted),
            FractionallySizedBox(
              widthFactor: v,
              child: Container(height: height, decoration: BoxDecoration(gradient: fill)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu progres: judul, "2 of 6 contents published", persen besar di kanan.
class StageProgressCard extends StatelessWidget {
  const StageProgressCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final double value; // 0..1
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(subtitle, style: text.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text('${(value * 100).round()}%', style: AppTextStyles.stat(size: 40)),
            ],
          ),
          const SizedBox(height: 16),
          ProgressBar(value: value),
        ],
      ),
    );
  }
}

/// Ring progres kecil dengan persen di tengah (untuk kartu campaign).
class CircularProgressBadge extends StatelessWidget {
  const CircularProgressBadge({super.key, required this.value, this.size = 48});

  final double value; // 0..1
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value.clamp(0.0, 1.0).toDouble()),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => CircularProgressIndicator(
                value: v,
                strokeWidth: 5,
                strokeCap: StrokeCap.round,
                backgroundColor: AppColors.surfaceMuted,
                color: AppColors.primary,
              ),
            ),
          ),
          Text('${(value * 100).round()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: size * 0.24, fontWeight: FontWeight.w600, color: AppColors.ink)),
        ],
      ),
    );
  }
}