import 'package:planly_mobile_app/features/content/models/content_item.dart';
import 'package:planly_mobile_app/shared/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

// Jalankan: flutter test test/content_item_test.dart
void main() {
  test('ContentItem fromMap -> toMap menjaga tanggal, jam, dan enum', () {
    final item = ContentItem.fromMap({
      'id': 'c1',
      'campaign_id': 'k1',
      'title': 'Teaser',
      'content_type': 'reel',
      'funnel_stage': 'awareness',
      'scheduled_date': '2026-10-01',
      'scheduled_time': '19:05:00',
      'status': 'briefed',
    });

    expect(item.contentType, ContentType.reel);
    expect(item.timeLabel, '19:05');

    final map = item.toMap();
    expect(map['scheduled_date'], '2026-10-01');
    expect(map['scheduled_time'], '19:05:00');
    expect(map['funnel_stage'], 'awareness');
    expect(map['content_pillar'], isNull);
  });
}
