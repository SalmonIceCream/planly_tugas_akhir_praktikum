/// Satu saran singkat dari AI (content / campaign / ads).
class AiInsight {
  const AiInsight(this.type, this.text);
  final String type;
  final String text;
}

/// Rekomendasi ads dari LLM. Ini RENCANA, bukan pengeluaran aktual.
class AdsRecommendation {
  const AdsRecommendation({
    required this.promote,
    required this.reason,
    required this.budgetMin,
    required this.budgetMax,
    required this.durationDays,
    required this.objective,
    this.mediaId,
    this.insights = const [],
  });

  final bool promote;
  final String? mediaId; // id postingan Instagram yang disarankan
  final String reason;
  final int budgetMin; // IDR
  final int budgetMax; // IDR
  final int durationDays;
  final String objective;
  final List<AiInsight> insights;

  /// [budgetRemaining] dan [mediaIds] datang dari data asli. Output LLM tidak
  /// dipercaya begitu saja: budget dipotong ke sisa budget, id postingan yang
  /// tidak ada di data dibuang, dan durasi dibatasi 1-14 hari.
  factory AdsRecommendation.fromJson(
      Map<String, dynamic> j, {
        required int budgetRemaining,
        required Set<String> mediaIds,
      }) {
    final cap = budgetRemaining < 0 ? 0 : budgetRemaining;
    var lo = _int(j['budget_min']).clamp(0, cap);
    var hi = _int(j['budget_max']).clamp(0, cap);
    if (hi < lo) {
      final t = lo;
      lo = hi;
      hi = t;
    }

    final id = j['target_media_id'];
    final insights = <AiInsight>[
      for (final i in ((j['insights'] as List?) ?? const []).take(3))
        if (i is Map && i['text'] is String)
          AiInsight(
            const {'content', 'campaign', 'ads'}.contains(i['type'])
                ? i['type'] as String
                : 'campaign',
            i['text'] as String,
          ),
    ];

    return AdsRecommendation(
      promote: j['recommendation'] == 'promote' && hi > 0,
      mediaId: (id is String && mediaIds.contains(id)) ? id : null,
      reason: (j['reason'] as String?)?.trim() ?? '',
      budgetMin: lo,
      budgetMax: hi,
      durationDays: _int(j['duration_days']).clamp(1, 14),
      objective: (j['objective'] as String?)?.trim() ?? '',
      insights: insights,
    );
  }

  static int _int(Object? v) =>
      v is num ? v.round() : (int.tryParse('$v') ?? 0);
}
