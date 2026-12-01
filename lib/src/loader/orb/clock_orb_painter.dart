import 'dart:math';
import 'package:flutter/material.dart';
import 'orb_theme.dart';
import 'orb_utils.dart';

/// The "watch" fill: a clean clockwise sweep from 12 o'clock that fills the
/// orb from 0 % to 100 %, with a progress arc on the rim, a leading dot and a
/// soft travelling shimmer.
class ClockOrbPainter extends CustomPainter {
  /// Fill progress (0.0 to 1.0).
  final double progress;

  /// Looping animation value (0.0 to 1.0) for the shimmer.
  final double animationValue;

  final OrbTheme theme;

  ClockOrbPainter({
    required this.progress,
    required this.animationValue,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = orbRadius(size);
    if (r <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: r);
    final level = progress.clamp(0.0, 1.0);

    drawOrbBase(canvas, center, r, rect, theme);

    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    final dim = orbLetter(theme, r, theme.unfilledLetterColor);
    final letterOffset =
        Offset(center.dx - dim.width / 2, center.dy - dim.height / 2);
    dim.paint(canvas, letterOffset);

    if (level > 0.004) {
      final fillPath = _pie(center, r, rect, level);

      canvas.save();
      canvas.clipPath(fillPath);

      canvas.drawCircle(
        center,
        r,
        Paint()
          ..shader = SweepGradient(
            startAngle: -pi / 2,
            endAngle: 3 * pi / 2,
            colors: [
              theme.primaryColor,
              theme.secondaryColor,
              theme.primaryColor,
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(rect),
      );

      if (theme.showBubbles) _shimmer(canvas, center, r);

      final bright = orbLetter(
        theme,
        r,
        theme.filledLetterColor,
        shadows: const [
          Shadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      );
      bright.paint(canvas, letterOffset);
      canvas.restore();
    }

    if (theme.showGlassShine) drawGlassShine(canvas, center, r);
    canvas.restore();

    // Progress arc on the rim
    if (level > 0.01) {
      final sweep = 2 * pi * level;
      canvas.drawArc(
        rect,
        -pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.butt
          ..shader = SweepGradient(
            colors: [
              theme.primaryColor.withValues(alpha: 0.4),
              theme.primaryColor,
              theme.secondaryColor,
            ],
            stops: const [0.0, 0.6, 1.0],
            transform: const GradientRotation(-pi / 2),
          ).createShader(rect),
      );

      // Leading dot
      if (level < 0.995) {
        final tip = Offset(
          center.dx + r * cos(-pi / 2 + sweep),
          center.dy + r * sin(-pi / 2 + sweep),
        );
        canvas.drawCircle(
          tip,
          4,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
        canvas.drawCircle(tip, 2.2, Paint()..color = Colors.white);
      }
    }

    drawOrbRim(canvas, center, r, rect, theme);
  }

  Path _pie(Offset center, double r, Rect rect, double level) {
    final path = Path();
    if (level >= 0.995) return path..addOval(rect);
    path
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx, center.dy - r)
      ..arcTo(rect, -pi / 2, 2 * pi * level, false)
      ..close();
    return path;
  }

  void _shimmer(Canvas canvas, Offset center, double r) {
    final a = animationValue * 2 * pi;
    final c = Offset(center.dx + r * 0.3 * cos(a), center.dy + r * 0.3 * sin(a));
    final rect = Rect.fromCircle(center: c, radius: r * 0.7);
    canvas.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant ClockOrbPainter old) =>
      old.progress != progress ||
      old.animationValue != animationValue ||
      old.theme != theme;
}
