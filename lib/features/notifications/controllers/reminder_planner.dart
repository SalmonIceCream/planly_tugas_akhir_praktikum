import '../../../core/services/notification_service.dart';
import '../../../shared/models/enums.dart';
import '../../campaigns/models/campaign.dart';
import '../../content/models/content_item.dart';
import '../../../l10n/l10n.dart';

/// Jam default pengingat jika konten tidak punya jam tayang.
const _defaultHour = 9;

/// ID notifikasi yang stabil. `kind` konten: 0 = H-1, 1 = waktu publish,
/// 2 = batas review (H-2), 3 = terlambat (H+1); campaign: 0 = hampir berakhir.
/// FNV-1a dari UUID, dijaga muat di int 32-bit (batas ID notifikasi Android).
int reminderId(String contentId, int kind) {
  var h = 0x811c9dc5;
  for (final u in contentId.codeUnits) {
    h ^= u;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return (h & 0x1FFFFFFF) * 4 + kind;
}

/// Susun pengingat dari daftar konten:
///  - H-1 pukul 09:00 (pengingat produksi)
///  - tepat di jadwal publish (jam konten, atau 09:00 jika belum diatur)
///  - H-2 pukul 09:00 bila konten belum masuk review (batas review)
///  - H+1 pukul 09:00 bila konten belum terbit (terlambat)
///  - H-1 pukul 09:00 sebelum campaign aktif/planning berakhir
/// Konten yang sudah terbit dan waktu yang sudah lewat dilewati.
/// ponytail: [limit] 60 karena iOS hanya menyimpan 64 notifikasi terjadwal.
List<Reminder> planReminders(
    Iterable<ContentItem> items,
    DateTime now, {
      Iterable<Campaign> campaigns = const [],
      int limit = 60,
    }) {
  final out = <Reminder>[];
  for (final c in items) {
    if (c.status == ContentStatus.published) continue;

    final d = c.scheduledDate;
    final t = c.scheduledTime;
    final publishAt = DateTime(d.year, d.month, d.day, t?.hour ?? _defaultHour, t?.minute ?? 0);
    final dayBefore = DateTime(d.year, d.month, d.day - 1, _defaultHour);

    if (dayBefore.isAfter(now)) {
      out.add(Reminder(
        id: reminderId(c.id, 0),
        when: dayBefore,
        title: l10n.remTomorrowTitle(c.title),
        body: l10n.remTomorrowBody(c.status.label),
      ));
    }
    final reviewBy = DateTime(d.year, d.month, d.day - 2, _defaultHour);
    final needsReview = c.status.index < ContentStatus.review.index;
    if (needsReview && reviewBy.isAfter(now)) {
      out.add(Reminder(
        id: reminderId(c.id, 2),
        when: reviewBy,
        title: l10n.remReviewTitle,
        body: l10n.remReviewBody(c.title, c.status.label),
      ));
    }
    final overdueAt = DateTime(d.year, d.month, d.day + 1, _defaultHour);
    if (overdueAt.isAfter(now)) {
      out.add(Reminder(
        id: reminderId(c.id, 3),
        when: overdueAt,
        title: l10n.remOverdueTitle,
        body: l10n.remOverdueBody(c.title),
      ));
    }
    if (publishAt.isAfter(now)) {
      out.add(Reminder(
        id: reminderId(c.id, 1),
        when: publishAt,
        title: l10n.remPublishTitle,
        body: c.title,
      ));
    }
  }
  for (final k in campaigns) {
    if (k.status != CampaignStatus.active && k.status != CampaignStatus.planning) continue;
    final e = k.endDate;
    final endsTomorrow = DateTime(e.year, e.month, e.day - 1, _defaultHour);
    if (endsTomorrow.isAfter(now)) {
      out.add(Reminder(
        id: reminderId(k.id, 0),
        when: endsTomorrow,
        title: l10n.remCampaignEndsTitle,
        body: k.title,
      ));
    }
  }
  out.sort((a, b) => a.when.compareTo(b.when));
  return out.take(limit).toList();
}