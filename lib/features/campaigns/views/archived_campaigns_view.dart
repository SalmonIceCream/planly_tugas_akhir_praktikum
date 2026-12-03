import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/search.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/l10n.dart';
import '../controllers/campaign_controller.dart';
import '../models/campaign.dart';

/// Daftar campaign yang diarsipkan. Dari sini campaign bisa dibuka (read-only
/// secara praktis) atau dikembalikan ke daftar utama.
class ArchivedCampaignsView extends ConsumerStatefulWidget {
  const ArchivedCampaignsView({super.key});

  @override
  ConsumerState<ArchivedCampaignsView> createState() =>
      _ArchivedCampaignsViewState();
}

class _ArchivedCampaignsViewState extends ConsumerState<ArchivedCampaignsView> {
  String _query = '';
  final _busy = <String>{}; // id campaign yang sedang dikembalikan

  bool get _id => context.l10n.localeName == 'id';

  Future<void> _restore(Campaign c) async {
    if (_busy.contains(c.id)) return;
    setState(() => _busy.add(c.id));
    try {
      await ref.read(campaignControllerProvider.notifier).unarchive(c.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(_id
              ? '"${c.title}" dikembalikan (status Planning).'
              : '"${c.title}" restored (status Planning).'),
        ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_id
            ? 'Gagal mengembalikan. Periksa koneksi internet kamu.'
            : "Couldn't restore. Check your internet connection."),
      ));
    } finally {
      if (mounted) setState(() => _busy.remove(c.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(campaignControllerProvider);
    final all = ref.watch(archivedCampaignsProvider);
    final q = _query.trim();
    final visible = all
        .where((c) => matchesQuery(q, [c.title, c.objective, c.targetAudience]))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(_id ? 'Arsip' : 'Archive')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(campaignControllerProvider.notifier).refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Text(
                _id
                    ? '${all.length} campaign diarsipkan'
                    : '${all.length} archived campaign${all.length == 1 ? '' : 's'}',
                style: text.bodyMedium,
              ),
              const SizedBox(height: 12),
              if (all.isNotEmpty)
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              const SizedBox(height: 16),
              if (async.isLoading && all.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 80),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (async.hasError && all.isEmpty)
                _Message(
                  icon: Icons.cloud_off_rounded,
                  title: context.l10n.campaignsLoadFailed,
                  body: context.l10n.pullToRetry,
                )
              else if (all.isEmpty)
                _Message(
                  icon: Icons.inventory_2_outlined,
                  title: _id ? 'Arsip masih kosong' : 'Archive is empty',
                  body: _id
                      ? 'Campaign yang kamu arsipkan akan muncul di sini.'
                      : 'Campaigns you archive will show up here.',
                )
              else if (visible.isEmpty)
                _Message(
                  icon: Icons.search_off_rounded,
                  title: context.l10n.notFound,
                  body: context.l10n.tryOtherKeyword,
                )
              else
                for (final c in visible)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ArchivedCard(
                      campaign: c,
                      restoring: _busy.contains(c.id),
                      restoreLabel: _id ? 'Kembalikan' : 'Restore',
                      onRestore: () => _restore(c),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArchivedCard extends StatelessWidget {
  const _ArchivedCard({
    required this.campaign,
    required this.restoring,
    required this.restoreLabel,
    required this.onRestore,
  });

  final Campaign campaign;
  final bool restoring;
  final String restoreLabel;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RouteNames.campaignDetail(campaign.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.event_rounded,
                      size: 18, color: AppColors.inkSoft),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      formatDateRange(campaign.startDate, campaign.endDate),
                      style: text.bodyMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: restoring ? null : onRestore,
                    icon: restoring
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.unarchive_outlined, size: 18),
                    label: Text(restoreLabel),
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

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body});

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
