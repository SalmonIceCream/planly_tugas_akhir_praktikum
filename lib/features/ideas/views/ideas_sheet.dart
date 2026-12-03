import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/chips.dart';
import '../../../core/widgets/glow_orb.dart';
import '../../campaigns/models/campaign.dart';
import '../../content/controllers/content_controller.dart';
import '../../content/models/content_item.dart';
import '../controllers/ideas_controller.dart';
import '../models/content_idea.dart';
import '../models/shake_detector.dart';
import '../../../l10n/l10n.dart';

/// Isi bottom sheet "Shake the idea": isyarat guncang -> satu ide per
/// guncangan -> tambah ke timeline. Guncang lagi untuk ide berikutnya.
///  - Accelerometer: mendeteksi guncangan & arahnya (lihat [ShakeDetector]).
///  - Gyroscope: putaran pergelangan memilih sudut "Behind the scenes".
class IdeasSheet extends ConsumerStatefulWidget {
  const IdeasSheet({super.key, required this.campaign});

  final Campaign? campaign;

  @override
  ConsumerState<IdeasSheet> createState() => _IdeasSheetState();
}

class _IdeasSheetState extends ConsumerState<IdeasSheet> {
  List<String> get _steps => [
    context.l10n.ideaStepContext,
    context.l10n.ideaStepCompose,
  ];

  final _detector = ShakeDetector();
  final _clock = Stopwatch()..start();
  StreamSubscription<UserAccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;
  IdeaAngle? _angle; // sudut ide yang sedang tampil; null = belum diguncang
  final _added = <String>{}; // judul ide yang sudah dimasukkan ke timeline
  int _step = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Guncangan bisa memicu auto-rotate; kunci potret selama sheet terbuka.
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    // HARDWARE: accelerometer "user" = percepatan linear tanpa gravitasi (m/s^2),
    // cocok untuk mendeteksi hentakan.
    _accSub = userAccelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen(_onAccel, onError: (_) {}); // tanpa sensor (emulator/web): tombol tetap bisa
    // HARDWARE: gyroscope = kecepatan putar (rad/s) pada tiga sumbu.
    _gyroSub = gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen((e) => _detector.feedGyro(_clock.elapsedMilliseconds, e.z), onError: (_) {});
    _ticker = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (mounted) setState(() => _step = (_step + 1).clamp(0, _steps.length - 1));
    });
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(const []); // kembali ke bawaan sistem
    _accSub?.cancel();
    _gyroSub?.cancel();
    _ticker?.cancel();
    super.dispose();
  }

  void _onAccel(UserAccelerometerEvent e) {
    final angle = _detector.feed(_clock.elapsedMilliseconds, e.x, e.y, e.z);
    if (angle != null) _shake(angle);
  }

  /// Satu guncangan = satu ide baru.
  void _shake(IdeaAngle angle) {
    if (!mounted || ref.read(ideasControllerProvider).isLoading) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _angle = angle;
      _step = 0;
    });
    ref.read(ideasControllerProvider.notifier).generate(widget.campaign, angle);
  }

  /// Tombol = cadangan untuk emulator/perangkat tanpa sensor; sudutnya acak.
  void _again() => _shake(IdeaAngle.values[math.Random().nextInt(IdeaAngle.values.length)]);

  /// Besok, ditahan di dalam periode campaign.
  DateTime _slot(Campaign c) {
    final d = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
    if (d.isBefore(c.startDate)) return DateUtils.dateOnly(c.startDate);
    if (d.isAfter(c.endDate)) return DateUtils.dateOnly(c.endDate);
    return d;
  }

  Future<void> _add(ContentIdea idea) async {
    final c = widget.campaign;
    if (c == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final date = _slot(c);
      await ref.read(contentActionsProvider).create(ContentItem(
        id: '',
        campaignId: c.id,
        title: idea.title,
        scheduledDate: date,
        contentType: idea.contentType,
        funnelStage: idea.funnelStage,
        pillar: idea.pillar,
        hook: idea.hook,
        // Jejak asal ide, supaya jelas ini saran dan bukan data resmi.
        notes: context.l10n.ideaNotes(_angle?.label ?? '-', idea.trend, idea.why),
      ));
      if (!mounted) return;
      setState(() => _added.add(idea.title));
      messenger.showSnackBar(SnackBar(
          content: Text(context.l10n.addedToTimeline(DateFormat('d MMM').format(date)))));
    } catch (_) {
      messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.addFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final state = ref.watch(ideasControllerProvider);

    return state.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 24),
            const GlowOrb(size: 88, sparkle: true, breathing: true),
            const SizedBox(height: 72),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(_steps[_step], key: ValueKey(_step), style: text.titleMedium),
            ),
            const SizedBox(height: 6),
            if (_angle != null) Text(context.l10n.angleLabel(_angle!.label), style: text.bodyMedium),
            const SizedBox(height: 24),
          ],
        ),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.primary),
            const SizedBox(height: 12),
            Text(
              e is Exception ? e.toString() : context.l10n.genericErrorRetry,
              style: text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (e.toString() == context.l10n.aiKeyMissing)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  context.l10n.fillGeminiKey,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 20),
            GhostButton(label: context.l10n.retry, icon: Icons.refresh_rounded, onPressed: _again),
          ],
        ),
      ),
      data: (idea) {
        // Belum diguncang: tampilkan isyarat.
        if (idea == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                const _ShakeHint(),
                const SizedBox(height: 24),
                Text(context.l10n.shakeYourPhone, style: text.titleLarge),
                const SizedBox(height: 6),
                Text(
                  context.l10n.shakeBody,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                GhostButton(
                    label: context.l10n.shuffleNoShake, icon: Icons.casino_outlined, onPressed: _again),
              ],
            ),
          );
        }
        final done = _added.contains(idea.title);
        // Alasan AI gagal (kuota, koneksi, key) saat jatuh ke ide bawaan.
        final aiError = ref.read(ideasControllerProvider.notifier).aiError;
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(context.l10n.ideasForYou, style: text.titleLarge)),
                  if (_angle != null) TagChip(_angle!.label, icon: Icons.auto_awesome_rounded),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.campaign == null
                    ? context.l10n.ideaGeneric
                    : context.l10n.forCampaign(widget.campaign!.title),
                style: text.bodyMedium,
              ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: SizedBox(
                  key: ValueKey(idea.title),
                  height: 330,
                  width: double.infinity,
                  child: _IdeaCard(idea),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.vibration_rounded, size: 16, color: AppColors.ink),
                  const SizedBox(width: 6),
                  Text(context.l10n.shakeAgain, style: text.bodyMedium),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  idea.fromAi
                      ? context.l10n.aiIdeaNote
                      : [context.l10n.builtinIdeaNote, if (aiError != null) aiError].join('\n'),
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              if (widget.campaign != null)
                GradientButton(
                  label: done ? context.l10n.alreadyAdded : context.l10n.addToTimeline,
                  icon: done ? Icons.check_rounded : Icons.add_rounded,
                  onPressed: done ? null : () => _add(idea),
                ),
              const SizedBox(height: 10),
              GhostButton(label: context.l10n.shuffleAgain, icon: Icons.casino_outlined, onPressed: _again),
            ],
          ),
        );
      },
    );
  }
}

/// Isyarat "guncang": ikon ponsel berayun tiga kali lalu jeda, berulang.
class _ShakeHint extends StatefulWidget {
  const _ShakeHint();

  @override
  State<_ShakeHint> createState() => _ShakeHintState();
}

class _ShakeHintState extends State<_ShakeHint> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = _c.value / 0.6; // 60% awal berayun, sisanya diam
        final angle = t < 1 ? math.sin(t * math.pi * 6) * 0.3 : 0.0;
        return Transform.rotate(angle: angle, child: child);
      },
      child: const Icon(Icons.phone_iphone_rounded, size: 72, color: AppColors.primary),
    );
  }
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard(this.idea);
  final ContentIdea idea;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      shadows: const [],
      color: AppColors.cream,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 6, runSpacing: 6, children: [
              TagChip(idea.contentType.label),
              TagChip(idea.funnelStage.label),
              if (idea.pillar.isNotEmpty) TagChip(idea.pillar),
            ]),
            const SizedBox(height: 14),
            Text(idea.title, style: text.titleLarge),
            if (idea.hook.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('“${idea.hook}”', style: text.bodyLarge),
            ],
            if (idea.trend.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(context.l10n.trendCaps, style: text.bodySmall?.copyWith(letterSpacing: 0.8)),
              const SizedBox(height: 2),
              Text(idea.trend, style: text.bodyMedium),
            ],
            if (idea.why.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(context.l10n.whyFitsCaps, style: text.bodySmall?.copyWith(letterSpacing: 0.8)),
              const SizedBox(height: 2),
              Text(idea.why, style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}