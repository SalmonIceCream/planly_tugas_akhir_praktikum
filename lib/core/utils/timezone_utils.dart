import 'package:flutter/material.dart' show TimeOfDay;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class AppZone {
  const AppZone(this.label, this.id);
  final String label; // tampilan: WIB, WITA, WIT, London
  final String id; // nama zona di database IANA
}

/// Zona waktu yang didukung. London otomatis mengikuti GMT/BST (musim panas).
const appZones = [
  AppZone('WIB', 'Asia/Jakarta'),
  AppZone('WITA', 'Asia/Makassar'),
  AppZone('WIT', 'Asia/Jayapura'),
  AppZone('London', 'Europe/London'),
];

class ZonedResult {
  const ZonedResult(this.zone, this.time, this.dayOffset);
  final AppZone zone;
  final tz.TZDateTime time;
  final int dayOffset; // selisih hari terhadap tanggal asal (-1, 0, +1)

  String get clock =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  /// Singkatan zona saat itu (mis. BST / GMT untuk London).
  String get abbreviation => time.timeZoneName;
}

bool _ready = false;
void _init() {
  if (_ready) return;
  tzdata.initializeTimeZones();
  _ready = true;
}

/// Mengubah satu jadwal ([date] + [time] di zona [from]) ke semua [appZones].
/// Memakai database zona waktu IANA, jadi aturan musim panas ikut dihitung.
List<ZonedResult> convertSchedule({
  required DateTime date,
  required TimeOfDay time,
  required AppZone from,
}) {
  _init();
  final src = tz.TZDateTime(
      tz.getLocation(from.id), date.year, date.month, date.day, time.hour, time.minute);
  final srcDay = DateTime.utc(src.year, src.month, src.day);

  return [
    for (final z in appZones)
          () {
        final t = tz.TZDateTime.from(src, tz.getLocation(z.id));
        final offset = DateTime.utc(t.year, t.month, t.day).difference(srcDay).inDays;
        return ZonedResult(z, t, offset);
      }(),
  ];
}

/// Jadwal di zona [from] -> tanggal + jam WIB (zona penyimpanan).
/// Tanggal bisa bergeser sehari, mis. 00:30 WIT = 22:30 WIB hari sebelumnya.
(DateTime, TimeOfDay) toWib(DateTime date, TimeOfDay time, AppZone from) {
  final r = convertSchedule(date: date, time: time, from: from).first.time;
  return (DateTime(r.year, r.month, r.day), TimeOfDay(hour: r.hour, minute: r.minute));
}