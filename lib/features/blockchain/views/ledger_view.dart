import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/ledger_controller.dart';
import '../models/ledger_block.dart';
import '../../../l10n/l10n.dart';

String _short(String h) => '${h.substring(0, 8)}…${h.substring(h.length - 6)}';

/// Ledger perubahan & persetujuan konten: rantai blok SHA-256 per campaign.
class LedgerView extends ConsumerWidget {
  const LedgerView({super.key, required this.campaignId});
  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final async = ref.watch(ledgerProvider(campaignId));

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: context.l10n.reload,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(ledgerProvider(campaignId)),
          ),
        ],
      ),
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.ledgerLoadFailed,
                      textAlign: TextAlign.center, style: text.bodyMedium),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => ref.invalidate(ledgerProvider(campaignId)),
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          ),
          data: (chain) {
            final broken = LedgerBlock.firstInvalid(chain);
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Text('Ledger', style: text.displaySmall),
                const SizedBox(height: 4),
                Text(
                  context.l10n.ledgerSubtitle,
                  style: text.bodyMedium,
                ),
                const SizedBox(height: 20),
                _StatusCard(count: chain.length, brokenAt: broken),
                const SizedBox(height: 20),
                if (chain.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      context.l10n.ledgerEmpty,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                  ),
                // Terbaru di atas.
                for (final b in chain.reversed)
                  _BlockCard(block: b, broken: broken != null && b.index >= broken),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.count, required this.brokenAt});
  final int count;
  final int? brokenAt;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ok = brokenAt == null;
    final color = ok ? AppColors.success : AppColors.danger;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(ok ? Icons.verified_rounded : Icons.gpp_bad_rounded,
                size: 36, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ok ? context.l10n.chainValid : context.l10n.chainBroken,
                      style: text.titleLarge?.copyWith(color: color)),
                  const SizedBox(height: 2),
                  Text(
                    ok
                        ? context.l10n.chainValidBody(count)
                        : context.l10n.chainBrokenBody('$brokenAt'),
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

class _BlockCard extends StatelessWidget {
  const _BlockCard({required this.block, required this.broken});
  final LedgerBlock block;
  final bool broken;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final when = DateFormat('d MMM yyyy, HH:mm')
        .format(DateTime.parse(block.ts).toLocal());
    final mono = text.bodyMedium?.copyWith(fontFamily: 'monospace', fontSize: 12);

    return Card(
      child: Theme(
        // Hilangkan garis pemisah bawaan ExpansionTile.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: Icon(Icons.link_rounded,
              color: broken ? AppColors.danger : AppColors.primary),
          title: Text('Block #${block.index} · ${block.action}',
              style: text.titleMedium),
          subtitle: Text(
            '${block.contentTitle.isEmpty ? context.l10n.untitled : block.contentTitle}\n'
                '${block.userName} · $when',
            style: text.bodyMedium,
          ),
          children: [
            Text('PREVIOUS HASH', style: text.bodyMedium?.copyWith(fontSize: 11, letterSpacing: 0.8)),
            SelectableText(block.prevHash, style: mono),
            const SizedBox(height: 10),
            Text('HASH', style: text.bodyMedium?.copyWith(fontSize: 11, letterSpacing: 0.8)),
            SelectableText(block.hash, style: mono),
            const SizedBox(height: 6),
            Text('${_short(block.prevHash)}  →  ${_short(block.hash)}', style: mono),
          ],
        ),
      ),
    );
  }
}