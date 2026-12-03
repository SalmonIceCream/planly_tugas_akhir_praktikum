import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/search.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../shared/models/enums.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/models/content_item.dart';
import '../../content/views/content_card.dart';
import '../controllers/campaign_controller.dart';
import '../models/campaign.dart';
import '../../../l10n/l10n.dart';

class CampaignListView extends ConsumerStatefulWidget {
  const CampaignListView({super.key});

  @override
  ConsumerState<CampaignListView> createState() => _CampaignListViewState();
}

class _CampaignListViewState extends ConsumerState<CampaignListView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(campaignControllerProvider);
    final titles = ref.watch(campaignTitlesProvider);
    final archivedCount = ref.watch(archivedCampaignsProvider).length;
    final q = _query.trim();
    // Konten ikut dicari (judul, brief, pillar, nama campaign).
    final contentHits = q.isEmpty
        ? const <ContentItem>[]
        : (ref.watch(allContentProvider).valueOrNull ?? const <ContentItem>[])
        .where((c) => matchesQuery(q, [
      c.title, c.hook, c.copy, c.cta, c.caption, c.hashtags,
      c.notes, c.pillar, titles[c.campaignId] ?? '',
    ]))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RouteNames.campaignNew),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New campaign'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(campaignControllerProvider.notifier).refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('Campaigns', style: text.displaySmall)),
                  // Pintu masuk ke arsip, dekat dengan fitur arsip itu sendiri.
                  Badge(
                    label: Text('$archivedCount'),
                    isLabelVisible: archivedCount > 0,
                    child: IconButton.filledTonal(
                      tooltip: context.l10n.localeName == 'id'
                          ? 'Lihat arsip'
                          : 'View archive',
                      icon: const Icon(Icons.inventory_2_outlined),
                      onPressed: () =>
                          context.push(RouteNames.campaignsArchived),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _query = ''),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...async.when<List<Widget>>(
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
                error: (_, __) => [
                  _MessageCard(
                    icon: Icons.cloud_off_rounded,
                    title: context.l10n.campaignsLoadFailed,
                    body: context.l10n.pullToRetry,
                  ),
                ],
                data: (list) {
                  // Campaign yang diarsipkan disembunyikan dari daftar.
                  final visible = list
                      .where((c) => c.status != CampaignStatus.archived)
                      .where((c) => matchesQuery(
                      q, [c.title, c.objective, c.targetAudience]))
                      .toList();
                  if (q.isNotEmpty && visible.isEmpty && contentHits.isEmpty) {
                    return [
                      _MessageCard(
                        icon: Icons.search_off_rounded,
                        title: context.l10n.notFound,
                        body: context.l10n.tryOtherKeyword,
                      ),
                    ];
                  }
                  if (q.isEmpty && visible.isEmpty) {
                    return [
                      _MessageCard(
                        icon: Icons.campaign_outlined,
                        title: context.l10n.noCampaignsYet,
                        body: context.l10n.noCampaignsBody,
                      ),
                    ];
                  }
                  return [
                    for (final c in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _CampaignCard(c),
                      ),
                    if (contentHits.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(context.l10n.content, style: text.titleLarge),
                      const SizedBox(height: 12),
                      for (final c in contentHits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ContentCard(
                            item: c,
                            onTap: () => context.push(
                                RouteNames.contentDetail(c.campaignId, c.id)),
                          ),
                        ),
                    ],
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampaignCard extends StatelessWidget {
  const _CampaignCard(this.campaign);

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RouteNames.campaignDetail(campaign.id)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      campaign.title,
                      style: text.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip.campaign(campaign.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                campaign.objective.isEmpty
                    ? 'Social media campaign'
                    : campaign.objective,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.event_rounded,
                      size: 18, color: AppColors.inkSoft),
                  const SizedBox(width: 6),
                  Text(
                    formatDateRange(campaign.startDate, campaign.endDate),
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(title, style: text.titleMedium),
            const SizedBox(height: 6),
            Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}