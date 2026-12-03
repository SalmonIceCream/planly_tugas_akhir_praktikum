import 'package:flutter/material.dart';

import '../../shared/models/enums.dart';
import '../theme/app_colors.dart';

/// Chip kecil berwarna untuk menampilkan status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  factory StatusChip.campaign(CampaignStatus status) => StatusChip(
    label: status.label,
    color: switch (status) {
      CampaignStatus.draft => AppColors.inkSoft,
      CampaignStatus.planning => AppColors.info,
      CampaignStatus.active => AppColors.success,
      CampaignStatus.completed => AppColors.primary,
      CampaignStatus.archived => AppColors.inkSoft,
    },
  );

  factory StatusChip.content(ContentStatus status) => StatusChip(
    label: status.label,
    color: switch (status) {
      ContentStatus.idea => AppColors.inkSoft,
      ContentStatus.briefed => AppColors.info,
      ContentStatus.inProduction => AppColors.warning,
      ContentStatus.review => AppColors.primary,
      ContentStatus.ready => AppColors.success,
      ContentStatus.published => AppColors.ink,
    },
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}