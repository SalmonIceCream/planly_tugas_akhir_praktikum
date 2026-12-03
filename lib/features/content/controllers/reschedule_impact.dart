import '../models/content_item.dart';

/// Jumlah konten LAIN di campaign yang sama yang akan "dilewati" jika [moving]
/// dipindah ke [newDate], yaitu konten yang tanggalnya berada di antara tanggal
/// lama dan tanggal baru. Jika > 0, urutan timeline campaign berubah dan
/// pengguna perlu diberi peringatan sebelum memindahkan.
int countSequenceConflicts(
    ContentItem moving,
    Iterable<ContentItem> all,
    DateTime newDate,
    ) {
  final from = moving.scheduledDate;
  if (newDate == from) return 0;
  final lo = newDate.isBefore(from) ? newDate : from;
  final hi = newDate.isBefore(from) ? from : newDate;
  return all
      .where((c) =>
  c.campaignId == moving.campaignId &&
      c.id != moving.id &&
      c.scheduledDate.isAfter(lo) &&
      c.scheduledDate.isBefore(hi))
      .length;
}