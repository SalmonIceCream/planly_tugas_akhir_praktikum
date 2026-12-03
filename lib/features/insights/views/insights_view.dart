import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/l10n.dart';
import '../controllers/instagram_controller.dart';
import '../models/ig_models.dart';

final _compact = NumberFormat.compact();

/// Tab Insights: performa Instagram asli (reach, engagement, per postingan).
class InsightsView extends ConsumerWidget {
  const InsightsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(igConnectionProvider);

    return SafeArea(
      child: conn.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _Message(
          icon: Icons.error_outline_rounded,
          title: context.l10n.connStatusFailed,
          action: context.l10n.retry,
          onTap: () => ref.invalidate(igConnectionProvider),
        ),
        data: (connected) => connected
            ? const _InsightsBody()
            : _Message(
          icon: Icons.insights_rounded,
          title: context.l10n.connectInstagram,
          subtitle: context.l10n.igConnectPitch,
          action: context.l10n.connect,
          onTap: () => context.push(RouteNames.instagramConnect),
        ),
      ),
    );
  }
}

class _InsightsBody extends ConsumerWidget {
  const _InsightsBody();

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(igAccountProvider);
    ref.invalidate(igReachProvider);
    ref.invalidate(igTotalsProvider);
    ref.invalidate(igMediaProvider);
    await ref.read(igMediaProvider.future).catchError((_) => <IgMedia>[]);
  }

  /// Postingan dengan engagement rate tertinggi; null jika kurang dari 2
  /// postingan yang punya data (tidak ada yang bisa dibandingkan).
  static String? _topId(List<IgMedia> items) {
    final rated = items.where((m) => m.engagementRate != null).toList();
    if (rated.length < 2) return null;
    return rated.reduce((a, b) => a.engagementRate! >= b.engagementRate! ? a : b).id;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final range = ref.watch(igRangeProvider);
    final account = ref.watch(igAccountProvider);
    final reach = ref.watch(igReachProvider);
    final totals = ref.watch(igTotalsProvider);
    final media = ref.watch(igMediaProvider);

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Text('Insights', style: text.displaySmall),
          const SizedBox(height: 4),
          Text(
            account.valueOrNull == null
                ? 'Instagram'
                : '@${account.value!.username} · ${context.l10n.followersCount(_compact.format(account.value!.followers))}',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 20),

          // Filter rentang tanggal
          Wrap(
            spacing: 8,
            children: [
              for (final d in const [7, 14, 30])
                ChoiceChip(
                  label: Text(context.l10n.nDays(d)),
                  selected: range == d,
                  selectedColor: AppColors.primarySoft,
                  onSelected: (_) => ref.read(igRangeProvider.notifier).state = d,
                ),
            ],
          ),
          const SizedBox(height: 16),

          _ReachCard(reach: reach),
          const SizedBox(height: 24),

          // Total akun: tetap terisi walau tidak ada postingan baru di rentang ini.
          Text(context.l10n.accountOverview, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(context.l10n.accountOverviewNote(range), style: text.bodyMedium),
          const SizedBox(height: 12),
          totals.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InlineError(
              message: e.toString(),
              onRetry: () => ref.invalidate(igTotalsProvider),
            ),
            data: (t) => _StatGrid(stats: [
              ('Views', _compact.format(t['views'] ?? 0)),
              (context.l10n.accountsEngaged, _compact.format(t['accounts_engaged'] ?? 0)),
              (context.l10n.interactions, _compact.format(t['total_interactions'] ?? 0)),
              ('Likes', _compact.format(t['likes'] ?? 0)),
              ('Comments', _compact.format(t['comments'] ?? 0)),
              ('Saves', _compact.format(t['saves'] ?? 0)),
              ('Shares', _compact.format(t['shares'] ?? 0)),
            ]),
          ),
          const SizedBox(height: 16),

          media.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InlineError(
              message: e.toString(),
              onRetry: () => ref.invalidate(igMediaProvider),
            ),
            data: (items) => items.isEmpty
                ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                context.l10n.noPostsInRange(range),
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(context.l10n.postPerformance, style: text.titleLarge),
                const SizedBox(height: 12),
                _Summary(items: items),
                const SizedBox(height: 24),
                Text(context.l10n.posts, style: text.titleLarge),
                const SizedBox(height: 12),
                for (final m in items) _MediaTile(media: m, top: m.id == _topId(items)),
              ],
            ),
          ),

          const SizedBox(height: 16),
          TextButton(
            onPressed: () => ref.read(igConnectionProvider.notifier).disconnect(),
            child: Text(context.l10n.disconnectInstagram),
          ),
        ],
      ),
    );
  }
}

class _ReachCard extends StatelessWidget {
  const _ReachCard({required this.reach});
  final AsyncValue<List<IgDailyReach>> reach;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: reach.when(
          loading: () => const SizedBox(
              height: 160, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text(e.toString(), style: text.bodyMedium),
          data: (days) {
            if (days.isEmpty) {
              return Text(context.l10n.noReachData, style: text.bodyMedium);
            }
            final total = days.fold<int>(0, (s, d) => s + d.value);
            final avg = total ~/ days.length;
            final peak = days.reduce((a, b) => a.value >= b.value ? a : b);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.dailyReach, style: text.bodyMedium),
                const SizedBox(height: 4),
                Text(context.l10n.avgPerDay(_compact.format(avg)),
                    style: text.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  context.l10n.reachTotalPeak(_compact.format(total),
                      _compact.format(peak.value), DateFormat('d MMM').format(peak.day)),
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 140,
                  child: LineChart(LineChartData(
                    minY: 0,
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < days.length; i++)
                            FlSpot(i.toDouble(), days[i].value.toDouble()),
                        ],
                        isCurved: true,
                        color: AppColors.primary,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                            show: true, color: AppColors.primarySoft),
                      ),
                    ],
                  )),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('d MMM').format(days.first.day),
                        style: text.bodyMedium),
                    Text(DateFormat('d MMM').format(days.last.day),
                        style: text.bodyMedium),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Total metrik dari postingan pada rentang terpilih.
class _Summary extends StatelessWidget {
  const _Summary({required this.items});
  final List<IgMedia> items;

  @override
  Widget build(BuildContext context) {
    int sum(int? Function(IgMedia) f) =>
        items.fold(0, (s, m) => s + (f(m) ?? 0));
    final rates = items.map((m) => m.engagementRate).whereType<double>();
    final avgEr =
    rates.isEmpty ? null : rates.reduce((a, b) => a + b) / rates.length;

    final stats = <(String, String)>[
      ('Reach', _compact.format(sum((m) => m.reach))),
      ('Eng. rate', avgEr == null ? '-' : '${avgEr.toStringAsFixed(2)}%'),
      ('Likes', _compact.format(sum((m) => m.likes))),
      ('Comments', _compact.format(sum((m) => m.comments))),
      ('Saves', _compact.format(sum((m) => m.saved))),
      ('Shares', _compact.format(sum((m) => m.shares))),
    ];

    return _StatGrid(stats: stats);
  }
}

/// Grid 2 kolom berisi pasangan (label, nilai).
class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.9,
      children: [
        for (final s in stats)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(s.$1, style: text.bodyMedium),
                  const SizedBox(height: 2),
                  Text(s.$2, style: text.titleLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.media, this.top = false});
  final IgMedia media;
  final bool top; // engagement rate tertinggi di rentang ini

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final er = media.engagementRate;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 64,
                height: 64,
                child: media.thumbnailUrl == null
                    ? ColoredBox(color: AppColors.divider)
                    : Image.network(
                  media.thumbnailUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  ColoredBox(color: AppColors.divider),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          media.caption.isEmpty ? context.l10n.noCaption : media.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                      ),
                      if (top) ...[
                        const SizedBox(width: 8),
                        StatusChip(label: context.l10n.topPost, color: AppColors.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormat('d MMM').format(media.timestamp)} · ${media.type.replaceAll('_', ' ').toLowerCase()}',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reach ${media.reach == null ? '-' : _compact.format(media.reach)}'
                        ' · ER ${er == null ? '-' : '${er.toStringAsFixed(2)}%'}'
                        ' · ♥ ${_compact.format(media.likes)}',
                    style: text.bodyMedium?.copyWith(color: AppColors.ink),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Comments ${_compact.format(media.comments)}'
                        ' · Saves ${media.saved == null ? '-' : _compact.format(media.saved)}'
                        ' · Shares ${media.shares == null ? '-' : _compact.format(media.shares)}',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Text(message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 12),
        TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.action,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            Text(title, style: text.headlineMedium, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: text.bodyMedium, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: onTap, child: Text(action)),
          ],
        ),
      ),
    );
  }
}