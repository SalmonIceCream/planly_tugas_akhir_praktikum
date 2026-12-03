import 'dart:convert';

import '../../../shared/models/enums.dart';
import '../../ai_assistant/data/ai_repository.dart';
import '../../../l10n/l10n.dart';

/// Satu ide konten hasil AI. [trend] adalah tren/topik yang mendasarinya
/// menurut hasil Google Search; ini ringkasan AI, bukan data resmi.
class ContentIdea {
  const ContentIdea({
    required this.title,
    required this.contentType,
    required this.funnelStage,
    required this.pillar,
    required this.hook,
    required this.trend,
    required this.why,
    this.fromAi = false,
  });

  final String title;
  final ContentType contentType;
  final FunnelStage funnelStage;
  final String pillar;
  final String hook;
  final String trend;
  final String why;
  final bool fromAi; // false = ide bawaan dari bank statis

  static String _s(Object? v) => (v is String) ? v.trim() : '';

  /// Null jika tidak ada judul (ide tidak berguna).
  static ContentIdea? fromJson(Map<String, dynamic> j) {
    final title = _s(j['title']);
    if (title.isEmpty) return null;
    return ContentIdea(
      title: title,
      contentType: ContentType.fromValue(_s(j['content_type'])),
      funnelStage: FunnelStage.fromValue(_s(j['funnel_stage'])),
      pillar: _s(j['pillar']),
      hook: _s(j['hook']),
      trend: _s(j['trend']),
      why: _s(j['why']),
      fromAi: true,
    );
  }
}

class IdeaBatch {
  const IdeaBatch(this.ideas, this.sources);
  final List<ContentIdea> ideas;
  final List<String> sources; // domain sumber Google Search

  /// Teks Gemini bisa dibungkus ```json ... ```; ambil objek JSON terluar.
  static IdeaBatch parse(GroundedAnswer a) {
    final t = a.text;
    final start = t.indexOf('{');
    final end = t.lastIndexOf('}');
    if (start < 0 || end <= start) {
      throw AiException(l10n.aiUnreadable);
    }
    try {
      final map = jsonDecode(t.substring(start, end + 1)) as Map<String, dynamic>;
      final ideas = (map['ideas'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ContentIdea.fromJson)
          .whereType<ContentIdea>()
          .take(5)
          .toList();
      if (ideas.isEmpty) throw AiException(l10n.aiNoIdeas);
      return IdeaBatch(ideas, a.sources);
    } on FormatException {
      throw AiException(l10n.aiUnreadable);
    }
  }
}