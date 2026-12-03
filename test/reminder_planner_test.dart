import 'package:planly_mobile_app/features/content/models/content_item.dart';
import 'package:planly_mobile_app/features/notifications/controllers/reminder_planner.dart';
import 'package:planly_mobile_app/shared/models/enums.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';

// Jalankan: flutter test test/reminder_planner_test.dart
void main() {
  ContentItem item(String id, DateTime date,
      {ContentStatus status = ContentStatus.idea, TimeOfDay? time}) =>
      ContentItem(
        id: id,
        campaignId: 'k',
        title: id,
        scheduledDate: date,
        scheduledTime: time,
        status: status,
      );

  test('planReminders: H-1 09:00 + waktu publish, lewati terbit & masa lalu', () {
    final now = DateTime(2026, 10, 5, 12);
    final a = item('a', DateTime(2026, 10, 8), time: const TimeOfDay(hour: 19, minute: 0));
    final b = item('b', DateTime(2026, 10, 6)); // tanpa jam -> 09:00
    final c = item('c', DateTime(2026, 10, 9), status: ContentStatus.published);
    final d = item('d', DateTime(2026, 10, 4)); // sudah lewat

    final r = planReminders([a, b, c, d], now);

    // Hanya jenis H-1 & publish yang dicek di sini (review/terlambat dites di bawah).
    final core = r.where((e) => e.id % 4 <= 1).toList();
    // b: H-1 (5 Okt 09:00) sudah lewat -> hanya publish 6 Okt 09:00
    expect(core.map((e) => e.when).toList(), [
      DateTime(2026, 10, 6, 9),
      DateTime(2026, 10, 7, 9),
      DateTime(2026, 10, 8, 19),
    ]);
    expect(r.map((e) => e.id).toSet().length, r.length);
    expect(planReminders([a, b], now, limit: 1).length, 1);
  });

  test('reminderId stabil, berbeda per jenis, muat di int 32-bit', () {
    expect(reminderId('abc', 1), reminderId('abc', 1));
    expect(reminderId('abc', 0) != reminderId('abc', 1), isTrue);
    expect(reminderId('abc', 1) <= 2147483647, isTrue);
  });

  test('review, terlambat, dan campaign berakhir', () {
    final now = DateTime(2026, 10, 1, 12);
    final idea = item('x', DateTime(2026, 10, 10)); // belum review
    final ready = item('y', DateTime(2026, 10, 10), status: ContentStatus.ready);
    final r = planReminders([idea, ready], now);
    String? when(String id, int kind) => r
        .where((e) => e.id == reminderId(id, kind))
        .map((e) => e.when.toString())
        .firstOrNull;

    expect(when('x', 2), DateTime(2026, 10, 8, 9).toString()); // H-2
    expect(when('y', 2), isNull); // sudah ready -> tidak perlu batas review
    expect(when('x', 3), DateTime(2026, 10, 11, 9).toString()); // H+1
  });
}
