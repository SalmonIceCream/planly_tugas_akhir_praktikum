import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Oranye logo (sedikit lebih terang dari [AppColors.primary]).
const logoOrange = Color(0xFFF26A1B);

/// Ikon Planly: kotak oranye berisi 4 ubin kalender, ubin terakhir tercentang.
/// Sumber bentuk: desain "Planly Logo" (viewBox 64).
class PlanlyMark extends StatelessWidget {
  const PlanlyMark({
    super.key,
    this.size = 48,
    this.color = logoOrange,
    this.cornerRadius = 15 / 64,
    this.background = true,
  });

  final double size;
  final Color color;

  /// Radius sudut relatif terhadap [size]; 0 = kotak penuh (ikon iOS).
  final double cornerRadius;

  /// false = hanya ubin (foreground ikon adaptif Android).
  final bool background;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _MarkPainter(color, cornerRadius, background),
      );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color, this.cornerRadius, this.background);

  final Color color;
  final double cornerRadius;
  final bool background;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 64;
    final paint = Paint()..isAntiAlias = true;

    if (background) {
      paint.color = color;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.width * cornerRadius)),
        paint,
      );
    }

    void tile(double x, double y, double opacity) {
      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x * u, y * u, 17 * u, 17 * u), Radius.circular(4 * u)),
        paint,
      );
    }

    tile(13, 13, 0.4);
    tile(34, 13, 0.4);
    tile(13, 34, 0.4);
    tile(34, 34, 1);

    canvas.drawPath(
      Path()
        ..moveTo(38.2 * u, 42.8 * u)
        ..lineTo(41.4 * u, 46 * u)
        ..lineTo(47 * u, 39.6 * u),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.color != color || old.cornerRadius != cornerRadius || old.background != background;
}

/// Logo lengkap: ikon + tulisan "planly". [size] = tinggi huruf.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 28, this.text = appName, this.color});

  final double size;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlanlyMark(size: size * 1.15),
        SizedBox(width: size * 0.28),
        Text(
          text.toLowerCase(),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontSize: size,
            fontWeight: FontWeight.w800,
            height: 1,
            letterSpacing: -size * 0.04,
            color: color ?? AppColors.ink,
          ),
        ),
      ],
    );
  }
}
