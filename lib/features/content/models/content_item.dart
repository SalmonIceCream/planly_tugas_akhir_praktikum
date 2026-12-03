import 'package:flutter/material.dart' show TimeOfDay;

import '../../../shared/models/enums.dart';

/// Satu konten di timeline campaign, termasuk content brief
/// (funnel, pillar, hook, copy, CTA, caption, hashtags).
class ContentItem {
  const ContentItem({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.scheduledDate,
    this.platform = 'instagram',
    this.contentType = ContentType.staticPost,
    this.funnelStage,
    this.pillar = '',
    this.scheduledTime,
    this.status = ContentStatus.idea,
    this.hook = '',
    this.copy = '',
    this.cta = '',
    this.caption = '',
    this.hashtags = '',
    this.notes = '',
    this.assetUrl,
  });

  final String id; // '' untuk konten baru yang belum disimpan
  final String campaignId;
  final String title;
  final String platform;
  final ContentType contentType;
  final FunnelStage? funnelStage;
  final String pillar;
  final DateTime scheduledDate;
  final TimeOfDay? scheduledTime;
  final ContentStatus status;
  final String hook;
  final String copy;
  final String cta;
  final String caption;
  final String hashtags;
  final String notes;
  final String? assetUrl; // URL foto di Supabase Storage

  /// "19:05", atau null jika jam belum diatur.
  String? get timeLabel {
    final t = scheduledTime;
    return t == null ? null : '${_two(t.hour)}:${_two(t.minute)}';
  }

  factory ContentItem.fromMap(Map<String, dynamic> m) => ContentItem(
    id: m['id'] as String,
    campaignId: m['campaign_id'] as String,
    title: m['title'] as String,
    platform: (m['platform'] as String?) ?? 'instagram',
    contentType: ContentType.fromValue(m['content_type'] as String?),
    funnelStage: m['funnel_stage'] == null
        ? null
        : FunnelStage.fromValue(m['funnel_stage'] as String),
    pillar: (m['content_pillar'] as String?) ?? '',
    scheduledDate: DateTime.parse(m['scheduled_date'] as String),
    scheduledTime: _parseTime(m['scheduled_time'] as String?),
    status: ContentStatus.fromValue(m['status'] as String?),
    hook: (m['hook'] as String?) ?? '',
    copy: (m['copy'] as String?) ?? '',
    cta: (m['cta'] as String?) ?? '',
    caption: (m['caption'] as String?) ?? '',
    hashtags: (m['hashtags'] as String?) ?? '',
    notes: (m['notes'] as String?) ?? '',
    assetUrl: m['asset_url'] as String?,
  );

  /// Untuk insert/update. created_by diisi otomatis oleh database (auth.uid()).
  Map<String, dynamic> toMap() => {
    'campaign_id': campaignId,
    'title': title,
    'platform': platform,
    'content_type': contentType.value,
    'funnel_stage': funnelStage?.value,
    'content_pillar': pillar.isEmpty ? null : pillar,
    'scheduled_date': scheduledDate.toIso8601String().substring(0, 10),
    'scheduled_time': timeLabel == null ? null : '$timeLabel:00',
    'status': status.value,
    'hook': hook,
    'copy': copy,
    'cta': cta,
    'caption': caption,
    'hashtags': hashtags,
    'notes': notes,
    'asset_url': assetUrl,
  };

  /// Kolom `time` dari Postgres berbentuk "HH:mm:ss".
  static TimeOfDay? _parseTime(String? s) {
    if (s == null || s.isEmpty) return null;
    final p = s.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}