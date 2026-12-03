import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../controllers/game_controller.dart';
import '../models/brick_breaker.dart';
import '../../../l10n/l10n.dart';

/// Brick Breaker: geser paddle, pantulkan bola, pecahkan semua bata.
class MiniGameView extends ConsumerWidget {
  const MiniGameView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: switch (game.phase) {
          GamePhase.idle => const _Intro(),
          GamePhase.playing => const _Play(),
          GamePhase.finished => _Result(game: game),
        },
      ),
    );
  }
}

class _Intro extends ConsumerWidget {
  const _Intro();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(gameStatsProvider).valueOrNull ?? const GameStats();
    final id = context.l10n.localeName == 'id';
    Widget tile(String label, int value) => Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text('$value', style: text.headlineMedium),
              const SizedBox(height: 2),
              Text(label, style: text.bodyMedium),
            ],
          ),
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text('Brick Breaker', style: text.displaySmall),
        const SizedBox(height: 4),
        Text(context.l10n.gameIntro,
            style: text.bodyMedium),
        const SizedBox(height: 24),
        Row(
          children: [
            tile(context.l10n.totalScore, stats.score),
            const SizedBox(width: 12),
            tile(context.l10n.bricksBroken, stats.bricks),
            const SizedBox(width: 12),
            tile(context.l10n.played, stats.played),
          ],
        ),
        const SizedBox(height: 12),
        Text(context.l10n.bestScore(stats.best), style: text.bodyMedium),
        const SizedBox(height: 32),
        if (stats.session != null) ...[
          FilledButton.icon(
            onPressed: () => ref
                .read(gameControllerProvider.notifier)
                .start(resume: stats.session),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(id
                ? 'Lanjutkan (Level ${stats.session!.level} · ${stats.session!.score} poin)'
                : 'Continue (Level ${stats.session!.level} · ${stats.session!.score} pts)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: ref.read(gameControllerProvider.notifier).start,
            child: Text(id ? 'Mulai baru' : 'New game'),
          ),
        ] else
          FilledButton(
            onPressed: ref.read(gameControllerProvider.notifier).start,
            child: Text(context.l10n.start),
          ),
      ],
    );
  }
}

class _Play extends ConsumerStatefulWidget {
  const _Play();

  @override
  ConsumerState<_Play> createState() => _PlayState();
}

class _PlayState extends ConsumerState<_Play>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final BrickBreaker _game;
  // Diambil di initState: `ref` tidak boleh dipakai di dispose().
  late final GameStatsNotifier _stats;
  final _frame = ValueNotifier<int>(0); // memicu repaint arena tiap frame
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  int _hud = 0; // jejak skor/nyawa/level, supaya HUD hanya rebuild saat berubah
  int _lastSavedLives = 3;

  @override
  void initState() {
    super.initState();
    _stats = ref.read(gameStatsProvider.notifier);
    final resume = ref.read(gameControllerProvider).resume;
    _game = resume == null ? BrickBreaker() : BrickBreaker.fromSnapshot(resume);
    _lastSavedLives = _game.lives;
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
  }

  /// Simpan progres. [remote] true = ikut dicadangkan ke Supabase.
  void _save({required bool remote}) {
    if (_game.gameOver) return; // permainan selesai dicatat lewat finish()
    unawaited(_stats.saveSession(_game.snapshot(), remote: remote));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _save(remote: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Keluar halaman di tengah permainan: progres tetap tersimpan. Ditunda ke
    // microtask supaya state provider tidak diubah saat pohon widget dibongkar.
    final snapshotOwner = _game;
    final stats = _stats;
    if (!snapshotOwner.gameOver) {
      final snap = snapshotOwner.snapshot();
      Future.microtask(() => stats.saveSession(snap));
    }
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _onTick(Duration now) {
    // Batasi dt supaya bola tidak melompat setelah app kembali dari background.
    final dt = math.min((now - _last).inMicroseconds / 1e6, 1 / 30);
    _last = now;
    final hits = _game.step(dt);
    if (hits > 0) {
      HapticFeedback.selectionClick();
      _save(remote: false); // ringan: hanya ke database lokal
    }
    if (_game.lives != _lastSavedLives) {
      _lastSavedLives = _game.lives;
      _save(remote: false);
    }
    _frame.value++;
    if (_game.gameOver) {
      _ticker.stop();
      ref
          .read(gameControllerProvider.notifier)
          .finish(score: _game.score, bricks: _game.broken, level: _game.level);
      return;
    }
    final hud = Object.hash(_game.score, _game.lives, _game.level, _game.launched);
    if (hud != _hud) setState(() => _hud = hud);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          Row(
            children: [
              Text('${_game.score}', style: text.headlineMedium),
              const SizedBox(width: 12),
              Text('Level ${_game.level}', style: text.bodyMedium),
              const Spacer(),
              for (var i = 0; i < 3; i++)
                Icon(
                  i < _game.lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: 22,
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1 / BrickBreaker.height,
                child: LayoutBuilder(
                  builder: (_, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _game.launch,
                    onHorizontalDragUpdate: (d) => _game.movePaddle(d.delta.dx / box.maxWidth),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: ColoredBox(
                        color: AppColors.surface,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(painter: _ArenaPainter(_game, _frame)),
                            if (!_game.launched)
                              Align(
                                alignment: const Alignment(0, 0.3),
                                child: Text(context.l10n.tapToLaunch, style: text.bodyMedium),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArenaPainter extends CustomPainter {
  _ArenaPainter(this.game, Listenable repaint) : super(repaint: repaint);
  final BrickBreaker game;

  static List<Color> get _rowColors => [
    AppColors.primaryDeep,
    AppColors.primary,
    AppColors.primaryLight,
    AppColors.coral,
    const Color(0xFFFFD9C2), // peach terang; tetap di mode gelap supaya bata terlihat
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width; // 1 satuan arena dalam piksel
    final paint = Paint();
    const gap = 2.0;

    for (final b in game.bricks) {
      if (!b.alive) continue;
      paint.color = _rowColors[b.row % _rowColors.length];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(b.left * u + gap, b.top * u + gap, BrickBreaker.brickW * u - gap * 2,
              BrickBreaker.brickH * u - gap * 2),
          const Radius.circular(6),
        ),
        paint,
      );
    }

    paint.color = AppColors.ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH((game.paddleX - BrickBreaker.paddleW / 2) * u, BrickBreaker.paddleY * u,
            BrickBreaker.paddleW * u, BrickBreaker.paddleH * u),
        Radius.circular(BrickBreaker.paddleH * u / 2),
      ),
      paint,
    );
    canvas.drawCircle(Offset(game.ballX * u, game.ballY * u), BrickBreaker.ballR * u, paint);
  }

  @override
  bool shouldRepaint(_ArenaPainter old) => old.game != game;
}

class _Result extends ConsumerWidget {
  const _Result({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final best = ref.watch(gameStatsProvider).valueOrNull?.best ?? 0;
    final msg = game.score > 0 && game.score >= best
        ? context.l10n.newRecord
        : game.level > 1
        ? context.l10n.reachedLevel(game.level)
        : context.l10n.keepGoing;

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events_rounded,
              size: 72, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(context.l10n.nPoints(game.score), style: text.displaySmall),
          const SizedBox(height: 4),
          Text(context.l10n.nBricksBroken(game.bricks), style: text.bodyLarge),
          const SizedBox(height: 12),
          Text(msg, textAlign: TextAlign.center, style: text.bodyMedium),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: ref.read(gameControllerProvider.notifier).start,
            child: Text(context.l10n.playAgain),
          ),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(context.l10n.done),
          ),
        ],
      ),
    );
  }
}
