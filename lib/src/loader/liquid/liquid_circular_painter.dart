import 'dart:math';
import 'package:flutter/material.dart';
import 'liquid_loading_theme.dart';

/// Premium "water in a glass orb" painter.
///
/// - Water level rises **linearly** from the bottom (0 % → 100 %).
/// - Two layered waves move smoothly in opposite directions; their height
///   fades to zero at 0 % and 100 %, so the final state is a perfect circle.
/// - Up to **2 characters** sit in the center. They are dim above the water
///   and bright where the water covers them.
/// - Soft glow, glass rim, glass highlight and tiny rising bubbles.
class LiquidCircularPainter extends CustomPainter {
  /// Water level (0.0 to 1.0).
  final double progress;

  /// Looping animation value (0.0 to 1.0) for waves and bubbles.
  final double animationValue;

  /// Visual theme configuration.
  final CustomLoadingTheme theme;

  LiquidCircularPainter({
    required this.progress,
    required this.animationValue,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = (min(size.width, size.height) / 2) - 4.0;
    if (r <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: r);
    final level = progress.clamp(0.0, 1.0);
    final t = animationValue;
    final scale = r / 34.0;

    // 1. Soft colored glow ===================================================
    canvas.drawCircle(
      center,
      r + 1,
      Paint()
        ..color = theme.primaryColor.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // 2. Glass bowl background ===============================================
    final bg = theme.backgroundColor;
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.3, -0.4),
          radius: 1.0,
          colors: [Color.lerp(bg, Colors.white, 0.10)!, bg],
        ).createShader(rect),
    );

    // Everything inside the bowl is clipped to the circle.
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));

    // 3. Unfilled letters (dim) ==============================================
    final text = theme.letter.characters.take(2).toString();
    final fontSize = text.characters.length > 1 ? r * 0.80 : r * 1.05;
    final letterSpacing = text.characters.length > 1 ? 1.0 : 0.0;

    TextPainter buildText(Color color, {List<Shadow>? shadows}) {
      return TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: letterSpacing,
            height: 1.0,
            color: color,
            shadows: shadows,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
    }

    final dim = buildText(theme.unfilledLetterColor);
    final letterOffset = Offset(
      center.dx - dim.width / 2,
      center.dy - dim.height / 2,
    );
    dim.paint(canvas, letterOffset);

    // 4. Water ===============================================================
    if (level > 0.003) {
      final left = center.dx - r;
      final right = center.dx + r;
      final bottom = center.dy + r + 2;
      // Linear rise. At level 1.0 the surface is above the rim (full circle).
      final top = center.dy + r - (2 * r + 3) * level;
      // Wave height fades to 0 at 0 % and 100 %.
      final amp = r * 0.085 * sin(level * pi);

      final phaseFront = t * 2 * pi;
      final phaseBack = -t * 2 * pi + 1.3;

      // Back wave (lighter, slower feeling, opposite direction)
      final backSurface = _surface(left, right, top - amp * 0.6, amp * 0.85,
          phaseBack, 1.35);
      final backFill = _closeToBottom(backSurface, left, right, bottom);
      canvas.drawPath(
        backFill,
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

      // Everything below is drawn only where the front water is.
      canvas.save();
      canvas.clipPath(frontFill);

      // Bubbles
      if (theme.showBubbles) {
        // x fraction, whole-number speed (seamless loop), radius, offset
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
            Paint()
              ..color = Colors.white.withValues(alpha: 0.32 * sin(p * pi)),
          );
        }
      }

      // Bright letters where the water covers them
      final bright = buildText(
        theme.filledLetterColor,
        shadows: const [
          Shadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      );
      bright.paint(canvas, letterOffset);

      canvas.restore();

      // Thin bright line along the water surface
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

    // 5. Glass highlight (upper-left crescent) ===============================
    if (theme.showGlassShine) {
      canvas.save();
      canvas.translate(center.dx - r * 0.30, center.dy - r * 0.52);
      canvas.rotate(-0.55);
      final shine = Rect.fromCenter(
        center: Offset.zero,
        width: r * 1.05,
        height: r * 0.50,
      );
      canvas.drawOval(
        shine,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.26),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(shine),
      );
      canvas.restore();

      // tiny specular dot
      canvas.drawCircle(
        Offset(center.dx - r * 0.50, center.dy - r * 0.50),
        r * 0.045,
        Paint()..color = Colors.white.withValues(alpha: 0.55),
      );
    }

    canvas.restore(); // end circle clip

    // 6. Glass rim ===========================================================
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = theme.trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = SweepGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            theme.primaryColor.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0.18),
            theme.primaryColor.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0.55),
          ],
        ).createShader(rect),
    );
  }

  /// Open path along a sine-wave water surface.
  Path _surface(double left, double right, double top, double amp,
      double phase, double cycles) {
    final w = right - left;
    final path = Path()..moveTo(left, top + amp * sin(phase));
    for (double x = 2; x <= w; x += 2) {
      final y = top + amp * sin((x / w) * 2 * pi * cycles + phase);
      path.lineTo(left + x, y);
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
  bool shouldRepaint(covariant LiquidCircularPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.theme != theme;
  }
}
