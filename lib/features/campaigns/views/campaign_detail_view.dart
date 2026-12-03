import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../shared/models/enums.dart';
import '../../content/views/campaign_timeline.dart';
import '../controllers/campaign_controller.dart';
import '../models/campaign.dart';
import 'campaign_location.dart';
import '../../../l10n/l10n.dart';

class CampaignDetailView extends ConsumerWidget {
  const CampaignDetailView({super.key, required this.campaignId});

  final String campaignId;

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.archiveCampaignQ),
        content: Text(context.l10n.archiveCampaignBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.archive)),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(campaignControllerProvider.notifier).archive(campaignId);
      if (context.mounted) context.pop();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.archiveFailed),
      ));
    }
  }

  Future<void> _unarchive(BuildContext context, WidgetRef ref) async {
    final id = context.l10n.localeName == 'id';
    try {
      await ref.read(campaignControllerProvider.notifier).unarchive(campaignId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(id
            ? 'Campaign dikembalikan ke daftar (status Planning).'
            : 'Campaign restored to the list (status Planning).'),
      ));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(id
            ? 'Gagal mengembalikan. Periksa koneksi internet kamu.'
            : "Couldn't restore. Check your internet connection."),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ref.watch(campaignByIdProvider(campaignId));

    if (campaign == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(context.l10n.campaignNotFound)),
      );
    }

    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Chat',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => context.push(RouteNames.campaignChat(campaignId)),
          ),
          IconButton(
            tooltip: 'Ledger',
            icon: const Icon(Icons.verified_outlined),
            onPressed: () => context.push(RouteNames.campaignLedger(campaignId)),
          ),
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(RouteNames.campaignEdit(campaignId)),
          ),
          if (campaign.status == CampaignStatus.archived)
            IconButton(
              tooltip: context.l10n.localeName == 'id'
                  ? 'Keluarkan dari arsip'
                  : 'Unarchive',
              icon: const Icon(Icons.unarchive_outlined),
              onPressed: () => _unarchive(context, ref),
            )
          else
            IconButton(
              tooltip: context.l10n.archive,
              icon: const Icon(Icons.archive_outlined),
              onPressed: () => _archive(context, ref),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip.campaign(campaign.status),
            ),
            const SizedBox(height: 12),
            Text(campaign.title, style: text.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '${formatDateRange(campaign.startDate, campaign.endDate)} · ${context.l10n.nDays(campaign.durationDays)}',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 24),
            // Progress + timeline + daftar konten per tanggal
            CampaignTimeline(campaign: campaign),
            const SizedBox(height: 24),
            if (campaign.hasLocation) ...[
              LocationCard(
                point: LatLng(campaign.latitude!, campaign.longitude!),
                name: campaign.locationName,
              ),
              const SizedBox(height: 24),
            ],
            _OverviewCard(campaign),
          ],
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard(this.campaign);

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Overview', style: text.titleLarge),
            const SizedBox(height: 16),
            _InfoRow('Objective',
                campaign.objective.isEmpty ? '-' : campaign.objective),
            _InfoRow('Target audience',
                campaign.targetAudience.isEmpty ? '-' : campaign.targetAudience),
            const Divider(height: 28),
            _InfoRow('Total budget', formatRupiah(campaign.budget)),
            _InfoRow(context.l10n.spentActual, formatRupiah(campaign.budgetSpent)),
            _InfoRow('Remaining', formatRupiah(campaign.budgetRemaining),
                highlight: true),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 4, child: Text(label, style: text.bodyMedium)),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: text.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: highlight ? AppColors.success : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}