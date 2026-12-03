import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../campaigns/models/campaign.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/models/content_item.dart';
import '../../insights/data/instagram_repository.dart';
import '../../insights/models/ig_models.dart';
import '../data/ai_repository.dart';
import '../models/ads_recommendation.dart';
import '../../../l10n/l10n.dart';

/// true = API key AI tersimpan di perangkat.
class AiKey extends AsyncNotifier<bool> {
  AiRepository get _repo => ref.read(aiRepositoryProvider);

  @override
  Future<bool> build() => _repo.hasKey();

  Future<void> save(String key) async {
    await _repo.saveKey(key);
    state = const AsyncData(true);
  }

  Future<void> clear() async {
    await _repo.clearKey();
    state = const AsyncData(false);
  }
}

final aiKeyProvider = AsyncNotifierProvider<AiKey, bool>(AiKey.new);

/// Campaign yang dipilih di halaman Ads Recommendation, dan mata uang tampilan.
final adsCampaignIdProvider = StateProvider<String?>((_) => null);
final adsCurrencyProvider = StateProvider<String>((_) => 'IDR');

/// Hasil analisis untuk satu campaign.
class AdsResult {
  const AdsResult(this.campaignId, this.recommendation, this.target);
  final String campaignId;
  final AdsRecommendation recommendation;
  final IgMedia? target; // postingan yang disarankan (jika ada)
}

class AdsController extends AsyncNotifier<AdsResult?> {
  @override
  Future<AdsResult?> build() async => null;

  Future<void> analyze(Campaign c) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _run(c));
  }

  Future<AdsResult> _run(Campaign c) async {
    // Postingan Instagram yang terbit dalam periode campaign.
    // ponytail: mengambil 30 hari terakhir saja (batas insight Instagram).
    final all = await ref.read(instagramRepositoryProvider).media(30);
    final end = c.endDate.add(const Duration(days: 1));
    final posts = all
        .where((m) => !m.timestamp.isBefore(c.startDate) && m.timestamp.isBefore(end))
        .toList();
    if (posts.isEmpty) {
      throw AiException(
          l10n.adsNoPosts);
    }

    final content = await ref.read(contentListProvider(c.id).future);
    Map<String, int> count(String? Function(ContentItem) key) {
      final m = <String, int>{};
      for (final i in content) {
        final k = key(i);
        if (k != null && k.isNotEmpty) m[k] = (m[k] ?? 0) + 1;
      }
      return m;
    }

    final ers = [for (final p in posts) if (p.engagementRate != null) p.engagementRate!];
    final top = [...posts]..sort((a, b) => (b.reach ?? -1).compareTo(a.reach ?? -1));
    final remaining = c.budgetRemaining.round();

    // Data terstruktur, bukan teks bebas.
    final input = {
      'campaign_objective': c.objective,
      'target_audience': c.targetAudience,
      'campaign_period': '${c.startDate.toIso8601String().substring(0, 10)} to '
          '${c.endDate.toIso8601String().substring(0, 10)}',
      'budget_total': c.budget.round(),
      'budget_spent_actual': c.budgetSpent.round(),
      'budget_remaining': remaining,
      'average_engagement_rate_percent':
          ers.isEmpty ? null : ers.fold<double>(0, (s, e) => s + e) / ers.length,
      'planned_content_by_pillar': count((i) => i.pillar),
      'planned_content_by_funnel': count((i) => i.funnelStage?.label),
      'posts': [
        for (final p in top.take(8))
          {
            'id': p.id,
            'type': p.type,
            'posted': p.timestamp.toIso8601String().substring(0, 10),
            'reach': p.reach,
            'engagement_rate_percent': p.engagementRate,
            'likes': p.likes,
            'comments': p.comments,
            'saves': p.saved,
            'shares': p.shares,
          },
      ],
    };

    final json = await ref.read(aiRepositoryProvider).recommend(input);
    final rec = AdsRecommendation.fromJson(
      json,
      budgetRemaining: remaining,
      mediaIds: {for (final p in posts) p.id},
    );
    final target = posts.where((p) => p.id == rec.mediaId).firstOrNull;
    return AdsResult(c.id, rec, target);
  }
}

final adsControllerProvider =
    AsyncNotifierProvider<AdsController, AdsResult?>(AdsController.new);
