import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../shared/models/enums.dart';
import '../models/content_item.dart';
import '../../../l10n/l10n.dart';

IconData contentTypeIcon(ContentType type) => switch (type) {
  ContentType.staticPost => Icons.image_outlined,
  ContentType.carousel => Icons.view_carousel_outlined,
  ContentType.reel => Icons.movie_outlined,
  ContentType.story => Icons.auto_stories_outlined,
  ContentType.video => Icons.videocam_outlined,
  ContentType.other => Icons.article_outlined,
};

/// Kartu ringkas konten (dipakai di timeline campaign, nanti juga di Home/Calendar).
class ContentCard extends StatelessWidget {
  const ContentCard({super.key, required this.item, required this.onTap});

  final ContentItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subtitle = [
      item.timeLabel ?? context.l10n.noTime,
      item.contentType.label,
      if (item.pillar.isNotEmpty) item.pillar,
    ].join(' · ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(contentTypeIcon(item.contentType),
                    color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: text.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip.content(item.status),
            ],
          ),
        ),
      ),
    );
  }
}