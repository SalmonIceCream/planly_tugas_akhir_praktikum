import 'package:planly_mobile_app/features/insights/models/ig_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IgMedia Unit Tests', () {
    test('IgMedia.fromMap parses map and insights map correctly', () {
      final m = IgMedia.fromMap(
        {
          'id': 'm1',
          'caption': 'Testing',
          'media_type': 'IMAGE',
          'permalink': 'https://instagram.com/p/123',
          'timestamp': '2026-10-01T10:00:00Z',
          'like_count': 50,
          'comments_count': 10,
        },
        {
          'reach': 1000,
          'total_interactions': 70,
          'saved': 5,
          'shares': 5,
        },
      );

      expect(m.id, 'm1');
      expect(m.likes, 50);
      expect(m.comments, 10);
      expect(m.reach, 1000);
      // ER = (70 / 1000) * 100 = 7.0%
      expect(m.engagementRate, closeTo(7.0, 0.001));
    });

    test('IgMedia engagementRate is null when reach or interactions is null or zero', () {
      final mNull = IgMedia.fromMap(
        {
          'id': 'm2',
          'caption': 'No reach',
          'permalink': 'https://instagram.com/p/124',
          'timestamp': '2026-10-01T10:00:00Z',
        },
        {},
      );
      expect(mNull.engagementRate, isNull);

      final mZero = IgMedia(
        id: 'm3',
        caption: 'Zero reach',
        type: 'IMAGE',
        permalink: 'https://instagram.com/p/125',
        timestamp: DateTime.now(),
        likes: 10,
        comments: 2,
        reach: 0,
        interactions: 12,
      );
      expect(mZero.engagementRate, isNull);
    });

    test('IgDailyReach instantiates correctly', () {
      final r = IgDailyReach(DateTime(2026, 10, 6), 1200);

      expect(r.value, 1200);
      expect(r.day.year, 2026);
      expect(r.day.month, 10);
      expect(r.day.day, 6);
    });
  });
}
