import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/enums.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../campaigns/models/campaign.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/models/content_item.dart';
import '../../content/views/content_card.dart';
import '../../ideas/widgets/idea_bubble.dart';
import '../../../l10n/l10n.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final user = Supabase.instance.client.auth.currentUser;
    final fullName = (user?.userMetadata?['full_name'] as String?) ?? '';
    final firstName = fullName.trim().split(' ').first;

    final async = ref.watch(allContentProvider);
    final titles = ref.watch(campaignTitlesProvider);
    final campaigns =
        ref.watch(campaignControllerProvider).valueOrNull ?? const <Campaign>[];

    void open(ContentItem c) =>
        context.push(RouteNames.contentDetail(c.campaignId, c.id));

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(allContentProvider);
                await Future.wait([
                  ref.read(allContentProvider.future),
                  ref.read(campaignControllerProvider.notifier).refresh(),
                ]);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 16),
                  Text(
                    '${_greeting()}${firstName.isEmpty ? '' : ', $firstName'} 👋',
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 28),
                  Text("Today's Content", style: text.titleLarge),
                  const SizedBox(height: 12),
                  ...async.when<List<Widget>>(
                    loading: () => const [
                      Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ],
                    error: (_, __) => [
                      _InfoCard(
                        context.l10n.homeLoadError,
                      ),
                    ],
                    data: (all) {
                      final today = DateUtils.dateOnly(DateTime.now());
                      final weekEnd = today.add(const Duration(days: 7));

                      final todays = all
                          .where((c) => DateUtils.isSameDay(c.scheduledDate, today))
                          .toList();
                      final upcoming = all
                          .where((c) =>
                      c.scheduledDate.isAfter(today) &&
                          !c.scheduledDate.isAfter(weekEnd))
                          .take(5)
                          .toList();

                      // Progress campaign yang masih berjalan (terbit / total konten).
                      final progressRows = <Widget>[];
                      for (final camp in campaigns) {
                        if (camp.status != CampaignStatus.active &&
                            camp.status != CampaignStatus.planning) {
                          continue;
                        }
                        final items =
                        all.where((i) => i.campaignId == camp.id).toList();
                        if (items.isEmpty) continue;
                        final done = items
                            .where((i) => i.status == ContentStatus.published)
                            .length;
                        progressRows.add(_ProgressRow(
                            title: camp.title, done: done, total: items.length));
                      }

                      return [
                        if (todays.isEmpty)
                          _InfoCard(context.l10n.noContentToday)
                        else
                          for (final c in todays)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ContentCard(item: c, onTap: () => open(c)),
                            ),
                        if (progressRows.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text('Campaign Progress', style: text.titleLarge),
                          const SizedBox(height: 12),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(children: progressRows),
                            ),
                          ),
                        ],
                        if (upcoming.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text('Upcoming', style: text.titleLarge),
                          const SizedBox(height: 12),
                          for (final c in upcoming)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _UpcomingRow(
                                item: c,
                                campaignTitle: titles[c.campaignId] ?? 'Campaign',
                                onTap: () => open(c),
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
          const Positioned(
            right: 20,
            bottom: 16,
            child: IdeaBubble(),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.title,
    required this.done,
    required this.total,
  });

  final String title;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: text.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              Text('$done/$total', style: text.bodyMedium),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 8,
              backgroundColor: AppColors.divider,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.campaignTitle,
    required this.onTap,
  });

  final ContentItem item;
  final String campaignTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final d = item.scheduledDate;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(DateFormat('d').format(d),
                        style: text.titleLarge
                            ?.copyWith(color: AppColors.primary)),
                    Text(DateFormat('MMM').format(d),
                        style: text.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        style: text.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      '${item.timeLabel ?? context.l10n.noTime} · $campaignTitle',
                      style: text.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
