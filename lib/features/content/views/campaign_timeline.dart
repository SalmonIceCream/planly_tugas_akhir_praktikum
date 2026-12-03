import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/timeline_indicator.dart';
import '../../../shared/models/enums.dart';
import '../../campaigns/models/campaign.dart';
import '../controllers/content_controller.dart';
import '../models/content_item.dart';
import 'content_card.dart';
import '../../../l10n/l10n.dart';

/// Bagian "progress + timeline" di halaman detail campaign.
/// Konten dikelompokkan per tanggal dan dihubungkan dengan garis timeline.
class CampaignTimeline extends ConsumerWidget {
  const CampaignTimeline({super.key, required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(contentListProvider(campaign.id));

    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 36, color: AppColors.primary),
              const SizedBox(height: 10),
              Text(context.l10n.contentLoadFailed, style: text.titleMedium),
              const SizedBox(height: 4),
              Text(context.l10n.checkConnection, style: text.bodyMedium),
              TextButton(
                onPressed: () =>
                    ref.invalidate(contentListProvider(campaign.id)),
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        ),
      ),
      data: (items) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProgressCard(items),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text('Timeline', style: text.titleLarge)),
              TextButton.icon(
                onPressed: () =>
                    context.push(RouteNames.contentNew(campaign.id)),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add content'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.timeline_rounded,
                          size: 40, color: AppColors.primary),
                      const SizedBox(height: 14),
                      Text(context.l10n.timelineEmpty, style: text.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        context.l10n.timelineEmptyBody,
                        style: text.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            _TimelineList(items),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard(this.items);

  final List<ContentItem> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = items.length;
    final published =
        items.where((c) => c.status == ContentStatus.published).length;
    final progress = total == 0 ? 0.0 : published / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Progress', style: text.titleLarge)),
                Text(
                  '${(progress * 100).round()}%',
                  style: text.titleLarge?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: AppColors.divider,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              total == 0
                  ? context.l10n.noScheduledContent
                  : context.l10n.publishedOfTotal(published, total),
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineList extends StatelessWidget {
  const _TimelineList(this.items);

  final List<ContentItem> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Kelompokkan konten per tanggal (DB sudah mengurutkan menurut tanggal).
    final groups = <DateTime, List<ContentItem>>{};
    for (final c in items) {
      groups.putIfAbsent(c.scheduledDate, () => []).add(c);
    }
    final dates = groups.keys.toList()..sort();

    return Column(
      children: [
        for (var i = 0; i < dates.length; i++)
          TimelineTile(
            isFirst: i == 0,
            isLast: i == dates.length - 1,
            // Hijau jika semua konten di tanggal itu sudah terbit.
            color: groups[dates[i]]!
                .every((c) => c.status == ContentStatus.published)
                ? AppColors.success
                : AppColors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('EEE, d MMM').format(dates[i]),
                    style: text.titleMedium),
                const SizedBox(height: 8),
                for (final c in groups[dates[i]]!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ContentCard(
                      item: c,
                      onTap: () => context
                          .push(RouteNames.contentDetail(c.campaignId, c.id)),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}