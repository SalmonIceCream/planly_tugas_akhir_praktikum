import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../l10n/l10n.dart';
import '../controllers/content_controller.dart';
import '../models/content_item.dart';
import 'content_card.dart';
import 'content_tracker.dart';
import 'timezone_card.dart';

/// Tampilan content brief yang mudah dipindai (scan).
class ContentDetailView extends ConsumerWidget {
  const ContentDetailView({
    super.key,
    required this.campaignId,
    required this.contentId,
  });

  final String campaignId;
  final String contentId;

  Future<void> _delete(
      BuildContext context, WidgetRef ref, ContentItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.deleteContentQ),
        content: Text(ctx.l10n.deleteContentBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.delete)),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ref.read(contentActionsProvider).delete(item);
      if (context.mounted) context.pop();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.deleteFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(contentListProvider(campaignId));
    final item = async.valueOrNull?.where((c) => c.id == contentId).firstOrNull;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: async.isLoading
              ? const CircularProgressIndicator()
              : Text(context.l10n.contentNotFound),
        ),
      );
    }

    final text = Theme.of(context).textTheme;
    final schedule = [
      DateFormat('EEE, d MMM yyyy').format(item.scheduledDate),
      if (item.timeLabel != null) item.timeLabel!,
    ].join(' · ');

    // Hanya tampilkan bagian brief yang sudah diisi.
    final sections = <(String, String)>[
      ('Hook', item.hook),
      ('Copy', item.copy),
      ('CTA', item.cta),
      ('Caption', item.caption),
      ('Hashtags', item.hashtags),
      ('Notes', item.notes),
    ].where((s) => s.$2.trim().isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push(RouteNames.contentEdit(campaignId, contentId)),
          ),
          IconButton(
            tooltip: context.l10n.delete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref, item),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusChip.content(item.status),
                if (item.funnelStage != null)
                  StatusChip(label: item.funnelStage!.label, color: AppColors.info),
                if (item.pillar.isNotEmpty)
                  StatusChip(label: item.pillar, color: AppColors.primary),
              ],
            ),
            const SizedBox(height: 14),
            Text(item.title, style: text.headlineMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.event_rounded,
                    size: 18, color: AppColors.inkSoft),
                const SizedBox(width: 6),
                Text(schedule, style: text.bodyMedium),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(contentTypeIcon(item.contentType),
                    size: 18, color: AppColors.inkSoft),
                const SizedBox(width: 6),
                Text(
                  '${item.contentType.label} · ${item.platform[0].toUpperCase()}${item.platform.substring(1)}',
                  style: text.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 20),
            ContentTracker(item: item),
            const SizedBox(height: 16),
            if (item.assetUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  item.assetUrl!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (item.scheduledTime != null) ...[
              TimezoneCard(date: item.scheduledDate, time: item.scheduledTime!),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: sections.isEmpty
                    ? Text(
                  context.l10n.briefEmpty,
                  style: text.bodyMedium,
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Content brief', style: text.titleLarge),
                    for (final s in sections) ...[
                      const SizedBox(height: 18),
                      Text(
                        s.$1.toUpperCase(),
                        style: text.bodyMedium?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // SelectableText: copy/caption bisa disalin ke Instagram.
                      SelectableText(
                        s.$2,
                        style: s.$1 == 'Hook'
                            ? text.titleLarge
                            : text.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}