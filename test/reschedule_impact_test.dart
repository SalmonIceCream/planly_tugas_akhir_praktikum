import 'package:planly_mobile_app/features/content/controllers/reschedule_impact.dart';
import 'package:planly_mobile_app/features/content/models/content_item.dart';
import 'package:flutter_test/flutter_test.dart';

// Jalankan: flutter test test/reschedule_impact_test.dart
void main() {
  ContentItem c(String id, int day) => ContentItem(
    id: id,
    campaignId: 'k',
    title: id,
    scheduledDate: DateTime(2026, 10, day),
  );

  test('countSequenceConflicts menghitung konten yang dilewati', () {
    final all = [c('a', 1), c('b', 3), c('c', 5), c('d', 8)];

    expect(countSequenceConflicts(all[0], all, DateTime(2026, 10, 6)), 2); // b, c
    expect(countSequenceConflicts(all[3], all, DateTime(2026, 10, 2)), 2); // c, b
    expect(countSequenceConflicts(all[1], all, DateTime(2026, 10, 4)), 0);
    expect(countSequenceConflicts(all[1], all, DateTime(2026, 10, 3)), 0);
  });
}
