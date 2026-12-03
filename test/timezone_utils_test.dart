import 'package:planly_mobile_app/core/utils/timezone_utils.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, String> clocks(DateTime d, TimeOfDay t) => {
    for (final r in convertSchedule(date: d, time: t, from: appZones.first))
      r.zone.label: r.clock,
  };

  test('WIB ke WITA, WIT, London (musim dingin = GMT)', () {
    final c = clocks(DateTime(2026, 12, 10), const TimeOfDay(hour: 19, minute: 30));
    expect(c, {'WIB': '19:30', 'WITA': '20:30', 'WIT': '21:30', 'London': '12:30'});
  });

  test('London mengikuti musim panas (BST = UTC+1)', () {
    final c = clocks(DateTime(2026, 10, 10), const TimeOfDay(hour: 19, minute: 30));
    expect(c['London'], '13:30');
  });

  test('melewati tengah malam menambah satu hari', () {
    final r = convertSchedule(
      date: DateTime(2026, 12, 10),
      time: const TimeOfDay(hour: 23, minute: 30),
      from: appZones.first,
    );
    expect(r[1].clock, '00:30'); // WITA
    expect(r[1].dayOffset, 1);
    expect(r[3].dayOffset, 0); // London 16:30 hari yang sama
  });

  test('toWib: 00:30 WIT -> 22:30 WIB hari sebelumnya', () {
    final (d, t) = toWib(DateTime(2026, 12, 10), const TimeOfDay(hour: 0, minute: 30), appZones[2]);
    expect(d, DateTime(2026, 12, 9));
    expect((t.hour, t.minute), (22, 30));
  });
}
