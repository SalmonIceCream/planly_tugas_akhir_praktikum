import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../l10n/l10n.dart';

/// Satu pengingat terjadwal. `when` adalah waktu lokal perangkat.
class Reminder {
  const Reminder({
    required this.id,
    required this.when,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime when;
  final String title;
  final String body;
}

/// Pembungkus fitur NATIVE: Local Notification (flutter_local_notifications).
/// Dipakai untuk pengingat H-1 produksi dan waktu publish konten.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // Antrean agar dua sync beruntun tidak saling menimpa.
  Future<void> _queue = Future.value();

  static NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'content_reminders',
      'Content reminders',
      channelDescription: l10n.notifChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  /// Dipanggil sekali di main(). Izin diminta terpisah lewat [requestPermission].
  Future<void> init() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings);
    } catch (e) {
      debugPrint('Gagal init notifikasi: $e');
    }
  }

  /// Android 13+ dan iOS wajib meminta izin notifikasi ke pengguna.
  Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Gagal meminta izin notifikasi: $e');
    }
  }

  /// Ganti SEMUA pengingat dengan daftar baru. Karena selalu dibangun ulang dari
  /// data terbaru, memindah tanggal / menghapus konten otomatis ikut memperbarui
  /// pengingat. Daftar kosong = hapus semua pengingat.
  Future<void> sync(Iterable<Reminder> reminders) {
    _queue = _queue.catchError((_) {}).then((_) => _apply(reminders));
    return _queue;
  }

  Future<void> cancelAll() => sync(const []);

  /// Untuk pengujian: notifikasi muncul 10 detik lagi lewat jalur penjadwalan asli.
  Future<void> scheduleTest() => _schedule(Reminder(
    id: 1,
    when: DateTime.now().add(const Duration(seconds: 10)),
    title: 'Planly',
    body: l10n.notifTestBody,
  ));

  Future<void> _apply(Iterable<Reminder> reminders) async {
    try {
      await _plugin.cancelAll();
      for (final r in reminders) {
        await _schedule(r);
      }
    } catch (e) {
      // Best-effort: gagal menjadwalkan tidak boleh membuat app error.
      debugPrint('Gagal menjadwalkan pengingat: $e');
    }
  }

  Future<void> _schedule(Reminder r) async {
    // Waktu dikirim sebagai instan absolut (UTC), jadi tidak bergantung pada
    // pengaturan zona waktu di package timezone.
    final u = r.when.toUtc();
    final at = tz.TZDateTime.utc(u.year, u.month, u.day, u.hour, u.minute, u.second);

    Future<void> go(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      r.id,
      r.title,
      r.body,
      at,
      _details,
      androidScheduleMode: mode,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
    );

    try {
      await go(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException {
      // Izin alarm presisi ditolak: pakai alarm tidak presisi (bisa tertunda).
      await go(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }
}