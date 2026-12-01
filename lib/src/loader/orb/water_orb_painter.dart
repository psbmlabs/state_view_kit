import 'dart:math';
import 'package:flutter/material.dart';
import 'orb_theme.dart';
import 'orb_utils.dart';

/// "Water in a glass orb". The level rises linearly from the bottom, two
/// layered waves move in opposite directions (their height fades to zero at
/// 0 % and 100 %), up to 2 characters sit in the center, and tiny bubbles rise
/// inside the water.
class WaterOrbPainter extends CustomPainter {
  /// Water level (0.0 to 1.0).
  final double progress;

  /// Looping animation value (0.0 to 1.0).
  final double animationValue;

  final OrbTheme theme;

  WaterOrbPainter({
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
    final t = animationValue;
    final scale = r / 34.0;

    drawOrbBase(canvas, center, r, rect, theme);

    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    // Dim letters
    final dim = orbLetter(theme, r, theme.unfilledLetterColor);
    final letterOffset =
        Offset(center.dx - dim.width / 2, center.dy - dim.height / 2);
    dim.paint(canvas, letterOffset);

    if (level > 0.003) {
      final left = center.dx - r;
      final right = center.dx + r;
      final bottom = center.dy + r + 2;
      final top = center.dy + r - (2 * r + 3) * level; // linear rise
      final amp = r * 0.085 * sin(level * pi);

      final phaseFront = t * 2 * pi;
      final phaseBack = -t * 2 * pi + 1.3;

      // Back wave
      final backSurface =
          _surface(left, right, top - amp * 0.6, amp * 0.85, phaseBack, 1.35);
      canvas.drawPath(
        _closeToBottom(backSurface, left, right, bottom),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.secondaryColor.withValues(alpha: 0.55),
              theme.primaryColor.withValues(alpha: 0.55),
            ],
          ).createShader(Rect.fromLTRB(left, top - amp * 2, right, bottom)),
      );

      // Front wave
      final frontSurface = _surface(left, right, top, amp, phaseFront, 1.0);
      final frontFill = _closeToBottom(frontSurface, left, right, bottom);
      canvas.drawPath(
        frontFill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.secondaryColor,
              theme.primaryColor,
              Color.lerp(theme.primaryColor, Colors.black, 0.28)!,
            ],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromLTRB(left, top - amp, right, bottom)),
      );

      canvas.save();
      canvas.clipPath(frontFill);

      if (theme.showBubbles) {
        const bubbles = <List<double>>[
          [0.30, 1, 2.4, 0.00],
          [0.55, 1, 1.7, 0.35],
          [0.72, 2, 2.0, 0.60],
          [0.44, 1, 1.4, 0.82],
        ];
        for (final b in bubbles) {
          final p = (t * b[1] + b[3]) % 1.0;
          final x = left + 2 * r * b[0] + sin(p * 4 * pi) * r * 0.03;
          final y = bottom - p * (bottom - top);
          canvas.drawCircle(
            Offset(x, y),
            b[2] * scale,
            Paint()..color = Colors.white.withValues(alpha: 0.32 * sin(p * pi)),
          );
        }
      }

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

      if (level < 0.985) {
        canvas.drawPath(
          frontSurface,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.38)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3 * max(scale, 0.6)
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    if (theme.showGlassShine) drawGlassShine(canvas, center, r);
    canvas.restore();

    drawOrbRim(canvas, center, r, rect, theme);
  }

  Path _surface(double left, double right, double top, double amp,
      double phase, double cycles) {
    final w = right - left;
    final path = Path()..moveTo(left, top + amp * sin(phase));
    for (double x = 2; x <= w; x += 2) {
      path.lineTo(left + x, top + amp * sin((x / w) * 2 * pi * cycles + phase));
    }
    path.lineTo(right, top + amp * sin(2 * pi * cycles + phase));
    return path;
  }

  Path _closeToBottom(Path surface, double left, double right, double bottom) {
    return Path.from(surface)
      ..lineTo(right, bottom)
      ..lineTo(left, bottom)
      ..close();
  }

  @override
  bool shouldRepaint(covariant WaterOrbPainter old) =>
      old.progress != progress ||
      old.animationValue != animationValue ||
      old.theme != theme;
}
