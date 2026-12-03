import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/glow_orb.dart';
import '../../../shared/models/enums.dart';
import '../../campaigns/controllers/campaign_controller.dart';
import '../../campaigns/models/campaign.dart';
import '../controllers/ideas_controller.dart';
import '../models/shake_detector.dart';
import '../views/ideas_sheet.dart';

/// Bubble melayang di Home. Guncang ponsel (atau tap) untuk membuat ide konten.
///  - Accelerometer: mendeteksi guncangan & arahnya (lihat [ShakeDetector]).
///  - Gyroscope: bubble ikut bergoyang saat ponsel diputar, dan putaran
///    pergelangan memilih sudut "Behind the scenes".
class IdeaBubble extends ConsumerStatefulWidget {
  const IdeaBubble({super.key});

  @override
  ConsumerState<IdeaBubble> createState() => _IdeaBubbleState();
}

class _IdeaBubbleState extends ConsumerState<IdeaBubble> {
  // KALIBRASI goyang bubble: _gain = seberapa jauh bergeser, _maxShift = batas (px),
  // _recenter = kecepatan kembali ke tengah.
  static const _gain = 22.0;
  static const _maxShift = 14.0;
  static const _recenter = 3.0;

  final _detector = ShakeDetector();
  final _clock = Stopwatch()..start();
  final _shift = ValueNotifier<Offset>(Offset.zero);
  StreamSubscription<UserAccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  int _lastGyroUs = 0;
  bool _busy = false; // true selama sheet terbuka

  // Sensor hanya hidup saat tab Home terlihat. Di tab lain TickerMode mati,
  // jadi stream dihentikan (hemat CPU/baterai; sebelumnya jalan terus ~50x/detik).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    TickerMode.valuesOf(context).enabled ? _listen() : _stop();
  }

  void _listen() {
    if (_accSub != null) return;
    // HARDWARE: accelerometer "user" = percepatan linear tanpa gravitasi (m/s^2),
    // cocok untuk mendeteksi hentakan.
    _accSub = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen(_onAccel, onError: (_) {}); // tanpa sensor (emulator/web): tap tetap bisa
    // HARDWARE: gyroscope = kecepatan putar (rad/s) pada tiga sumbu.
    // uiInterval (~60 ms) cukup untuk efek goyang bubble.
    _gyroSub = gyroscopeEventStream(samplingPeriod: SensorInterval.uiInterval)
        .listen(_onGyro, onError: (_) {});
  }

  void _stop() {
    _accSub?.cancel();
    _gyroSub?.cancel();
    _accSub = _gyroSub = null;
    _lastGyroUs = 0;
  }

  @override
  void dispose() {
    _stop();
    _shift.dispose();
    super.dispose();
  }

  /// Hanya aktif jika Home yang sedang terlihat (bukan tab lain / halaman di atasnya).
  bool get _homeVisible {
    if (!mounted || !TickerMode.valuesOf(context).enabled) return false;
    final path = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
    return path == RouteNames.home;
  }

  void _onAccel(UserAccelerometerEvent e) {
    final angle = _detector.feed(_clock.elapsedMilliseconds, e.x, e.y, e.z);
    if (angle != null && !_busy && _homeVisible) _open(angle);
  }

  void _onGyro(GyroscopeEvent e) {
    final ms = _clock.elapsedMilliseconds;
    _detector.feedGyro(ms, e.z);

    // Bubble bergeser berlawanan arah putaran, lalu pelan-pelan kembali ke tengah.
    final us = _clock.elapsedMicroseconds;
    final dt = _lastGyroUs == 0 ? 0.0 : math.min((us - _lastGyroUs) / 1e6, 0.1);
    _lastGyroUs = us;
    final decay = math.exp(-dt * _recenter);
    _shift.value = Offset(
      ((_shift.value.dx - e.y * dt * _gain) * decay).clamp(-_maxShift, _maxShift),
      ((_shift.value.dy - e.x * dt * _gain) * decay).clamp(-_maxShift, _maxShift),
    );
  }

  /// Campaign yang paling relevan: yang sedang berjalan, lalu yang direncanakan.
  Campaign? _pick(List<Campaign> list) {
    for (final s in [CampaignStatus.active, CampaignStatus.planning]) {
      final m = list.where((c) => c.status == s);
      if (m.isNotEmpty) return m.first;
    }
    return null;
  }

  Future<void> _open(IdeaAngle angle) async {
    if (_busy) return;
    _busy = true;
    HapticFeedback.mediumImpact();

    final campaign = _pick(ref.read(campaignControllerProvider).valueOrNull ?? const []);
    ref.read(ideasControllerProvider.notifier).generate(campaign, angle);
    await showAppBottomSheet<void>(
      context,
      builder: (_) => IdeasSheet(campaign: campaign),
    );
    _busy = false;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tap = cadangan untuk emulator/perangkat tanpa sensor; sudutnya acak.
      onTap: () => _open(IdeaAngle.values[math.Random().nextInt(IdeaAngle.values.length)]),
      child: ValueListenableBuilder<Offset>(
        valueListenable: _shift,
        builder: (_, o, child) => Transform.translate(offset: o, child: child),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlowOrb(size: 60, sparkle: true, breathing: true),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(100),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              child: Text('Shake for ideas',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.ink)),
            ),
          ],
        ),
      ),
    );
  }
}