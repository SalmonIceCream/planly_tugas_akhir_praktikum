import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_gradients.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';

/// Kartu AI di atas aiSurface: ikon ✦ + "AI Insight" + satu kalimat.
/// Selalu berlabel AI supaya tidak tertukar dengan data nyata.
class AIInsightCard extends StatelessWidget {
  const AIInsightCard({super.key, required this.text, this.label = 'AI Insight', this.onTap});

  final String text;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      gradient: AppGradients.of(context).aiSurface,
      shadows: const [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: AppColors.peach, shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.onSoft),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(label,
                  style: t.labelLarge?.copyWith(color: AppColors.onSoft)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(text, style: t.bodyLarge),
        ],
      ),
    );
  }
}