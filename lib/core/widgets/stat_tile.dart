import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';

/// Angka besar + label + caption delta, untuk bento grid 2 kolom.
/// [highlight] = latar oranye solid; pakai untuk SATU metrik terpenting saja.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.highlight = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String? delta; // mis. "+3.2% from last week"
  final bool highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = highlight ? Colors.white : AppColors.ink;
    final sub = highlight ? Colors.white.withValues(alpha: 0.85) : null;

    return AppCard(
      onTap: onTap,
      color: highlight ? AppColors.primary : AppColors.surface,
      shadows: highlight ? AppShadows.orange : AppShadows.card,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: text.bodyMedium?.copyWith(color: sub),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: sub ?? AppColors.textTertiary),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(value, style: AppTextStyles.stat(color: fg)),
          if (delta != null) ...[
            const SizedBox(height: 4),
            Text(delta!, style: text.bodySmall?.copyWith(color: sub)),
          ],
        ],
      ),
    );
  }
}