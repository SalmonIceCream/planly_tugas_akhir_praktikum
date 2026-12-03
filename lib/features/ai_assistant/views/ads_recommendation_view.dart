import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../campaigns/models/campaign.dart';
import '../../insights/controllers/instagram_controller.dart';
import '../controllers/ads_controller.dart';
import '../data/ai_repository.dart';
import '../data/currency_repository.dart';
import '../models/ads_recommendation.dart';
import '../../../l10n/l10n.dart';

/// Format nominal IDR yang sudah dikonversi ke mata uang tampilan.
String _money(CurrencyRates? rates, num idr, String code) {
  if (code == 'IDR' || rates == null) return formatRupiah(idr);
  final v = rates.convert(idr, code);
  final symbol = code == 'USD' ? r'$' : r'S$';
  return NumberFormat.currency(locale: 'en_US', symbol: symbol, decimalDigits: 2)
      .format(v);
}

/// Rekomendasi ads berbasis data Instagram + budget campaign.
/// Ini alat perencanaan; tidak ada iklan yang benar-benar dijalankan.
class AdsRecommendationView extends ConsumerWidget {
  const AdsRecommendationView({super.key});

  Future<bool> _askKey(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.aiKeyTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.aiKeyBody,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(hintText: 'API key'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.save)),
        ],
      ),
    );
    final key = c.text.trim();
    c.dispose();
    if (ok != true || key.isEmpty) return false;
    await ref.read(aiKeyProvider.notifier).save(key);
    return true;
  }

  Future<void> _analyze(
      BuildContext context, WidgetRef ref, Campaign campaign) async {
    final hasKey = await ref.read(aiRepositoryProvider).hasKey();
    if (!hasKey) {
      if (!context.mounted) return;
      if (!await _askKey(context, ref)) return;
    }
    await ref.read(adsControllerProvider.notifier).analyze(campaign);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final campaigns = (ref.watch(campaignControllerProvider).valueOrNull ??
        const <Campaign>[])
        .toList();
    final selectedId = ref.watch(adsCampaignIdProvider);
    final campaign =
        campaigns.where((c) => c.id == selectedId).firstOrNull ??
            campaigns.firstOrNull;
    final igConnected = ref.watch(igConnectionProvider).valueOrNull ?? false;
    final result = ref.watch(adsControllerProvider);
    final rates = ref.watch(currencyRatesProvider);
    final currency = ref.watch(adsCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: context.l10n.changeAiKey,
            icon: const Icon(Icons.key_rounded),
            onPressed: () => _askKey(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Text('Ads Recommendation', style: text.displaySmall),
            const SizedBox(height: 4),
            Text(
              context.l10n.adsRecIntro,
              style: text.bodyMedium,
            ),
            const SizedBox(height: 20),
            if (campaign == null)
              Text(context.l10n.createCampaignFirst,
                  style: text.bodyMedium)
            else if (!igConnected)
              _Hint(
                text: context.l10n.connectIgFirst,
                action: context.l10n.connect,
                onTap: () => context.push(RouteNames.instagramConnect),
              )
            else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in campaigns)
                      ChoiceChip(
                        label: Text(c.title),
                        selected: c.id == campaign.id,
                        selectedColor: AppColors.primarySoft,
                        onSelected: (_) =>
                        ref.read(adsCampaignIdProvider.notifier).state = c.id,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _BudgetCard(campaign: campaign, rates: rates.valueOrNull, currency: currency),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed:
                  result.isLoading ? null : () => _analyze(context, ref, campaign),
                  icon: result.isLoading
                      ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Colors.white))
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(result.isLoading ? context.l10n.analyzing : context.l10n.analyzeWithAi),
                ),
                const SizedBox(height: 20),
                if (result.hasError && !result.isLoading)
                  _Hint(text: result.error.toString()),
                if (result.valueOrNull != null &&
                    result.value!.campaignId == campaign.id) ...[
                  _CurrencyPicker(rates: rates),
                  const SizedBox(height: 12),
                  _ResultCard(
                      result: result.value!,
                      rates: rates.valueOrNull,
                      currency: currency),
                  const SizedBox(height: 16),
                  for (final i in result.value!.recommendation.insights)
                    _InsightTile(insight: i),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.adsDisclaimer,
                    style: text.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ],
              ],
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard(
      {required this.campaign, required this.rates, required this.currency});
  final Campaign campaign;
  final CurrencyRates? rates;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget row(String l, num v, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: text.bodyMedium),
          Text(_money(rates, v, currency),
              style: bold ? text.titleMedium : text.bodyLarge),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            row('Total budget', campaign.budget),
            row(context.l10n.usedActual, campaign.budgetSpent),
            row(context.l10n.remaining, campaign.budgetRemaining, bold: true),
          ],
        ),
      ),
    );
  }
}

class _CurrencyPicker extends ConsumerWidget {
  const _CurrencyPicker({required this.rates});
  final AsyncValue<CurrencyRates> rates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final current = ref.watch(adsCurrencyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final c in CurrencyRates.supported)
              ChoiceChip(
                label: Text(c),
                selected: current == c,
                selectedColor: AppColors.primarySoft,
                onSelected: (_) => ref.read(adsCurrencyProvider.notifier).state = c,
              ),
          ],
        ),
        const SizedBox(height: 6),
        rates.when(
          loading: () => Text(context.l10n.loadingRates, style: text.bodyMedium),
          error: (e, _) => Text(context.l10n.shownInIdr(e),
              style: text.bodyMedium),
          data: (r) => Text(
            context.l10n.ratesAsOf(DateFormat('d MMM yyyy, HH:mm').format(r.updated.toLocal())),
            style: text.bodyMedium?.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(
      {required this.result, required this.rates, required this.currency});
  final AdsResult result;
  final CurrencyRates? rates;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final r = result.recommendation;
    final t = result.target;

    Widget line(String l, String v) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: text.bodyMedium),
          Flexible(
              child: Text(v,
                  textAlign: TextAlign.end, style: text.bodyLarge)),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              r.promote ? context.l10n.promoteThis : context.l10n.noAdsNeeded,
              style: text.headlineMedium,
            ),
            if (t != null) ...[
              const SizedBox(height: 12),
              Text(
                t.caption.isEmpty ? context.l10n.noCaption : t.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
              Text(
                '${t.type.replaceAll('_', ' ').toLowerCase()} · '
                    '${DateFormat('d MMM').format(t.timestamp)}',
                style: text.bodyMedium,
              ),
            ],
            if (r.reason.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(context.l10n.why, style: text.bodyMedium),
              const SizedBox(height: 2),
              Text(r.reason, style: text.bodyLarge),
            ],
            if (r.promote) ...[
              const SizedBox(height: 8),
              line(
                context.l10n.suggestedBudget,
                '${_money(rates, r.budgetMin, currency)} – ${_money(rates, r.budgetMax, currency)}',
              ),
              line(context.l10n.duration, context.l10n.nDays(r.durationDays)),
              if (r.objective.isNotEmpty) line('Objective', r.objective),
            ],
          ],
        ),
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.insight});
  final AiInsight insight;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = switch (insight.type) {
      'content' => 'Content',
      'ads' => 'Ads',
      _ => 'Campaign',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(),
                style: text.bodyMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8)),
            const SizedBox(height: 4),
            Text(insight.text, style: text.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, this.action, this.onTap});
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
          if (action != null) ...[
            const SizedBox(height: 8),
            TextButton(onPressed: onTap, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}