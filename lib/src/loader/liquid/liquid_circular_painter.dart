import 'dart:math';
import 'package:flutter/material.dart';
import 'liquid_loading_theme.dart';

/// CustomPainter rendering a circular orb with a centered letter and
/// a clean clockwise filling animation from 0% to 100%.
///
/// Designed for a polished, modern e-commerce aesthetic — no cartoon
/// bubbles, sparkle stars, or sloshing liquid waves.
class LiquidCircularPainter extends CustomPainter {
  /// Progress of the clockwise fill (0.0 to 1.0).
  final double progress;

  /// Continuous animation value (0.0 to 1.0) for shimmer sweep.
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
    final radius = (min(size.width, size.height) / 2) - 4.0;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final clampedProgress = progress.clamp(0.0, 1.0);

    // 1. Subtle outer shadow (soft drop shadow, not an anime aura) ===========
    final shadowPaint = Paint()
      ..color = theme.primaryColor.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, radius + 1, shadowPaint);

    // 2. Inner background disc ===============================================
    final bgPaint = Paint()
      ..color = theme.backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // 3. Outer track ring (thin, subtle) =====================================
    final trackPaint = Paint()
      ..color = theme.trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, trackPaint);

    // 4. Base unfilled letter in the center ==================================
    final fontSize = radius * 1.08;
    final baseText = TextPainter(
      text: TextSpan(
        text: theme.letter,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: theme.unfilledLetterColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final letterOffset = Offset(
      (size.width - baseText.width) / 2,
      (size.height - baseText.height) / 2 - (radius * 0.04),
    );
    baseText.paint(canvas, letterOffset);

    // 5. Clockwise solid fill (0% to 100%) ===================================
    if (clampedProgress > 0.005) {
      final fillPath = _buildClockwiseFillPath(
        center: center,
        radius: radius,
        progress: clampedProgress,
        rect: rect,
      );

      canvas.save();
      canvas.clipPath(fillPath);

      // A) Smooth gradient fill (clean sweep, no sloshing)
      final fillPaint = Paint()
        ..shader = SweepGradient(
          center: Alignment.center,
          startAngle: -pi / 2,
          endAngle: 3 * pi / 2,
          colors: [
            theme.primaryColor,
            theme.secondaryColor,
            theme.primaryColor,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, radius, fillPaint);

      // B) Travelling shimmer highlight (replaces bubbles + slosh)
      if (theme.showBubbles || theme.showGlassShine) {
        _drawShimmerSweep(canvas, center, radius, rect);
      }

      // C) Filled letter with clean gradient
      final filledText = TextPainter(
        text: TextSpan(
          text: theme.letter,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  theme.filledLetterColor,
                ],
              ).createShader(rect),
            shadows: [
              Shadow(
                color: theme.primaryColor.withValues(alpha: 0.4),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      filledText.paint(canvas, letterOffset);

      canvas.restore();
    }

    // 6. Active progress arc along the outer rim =============================
    if (clampedProgress > 0.01) {
      _drawProgressArc(canvas, center, radius, clampedProgress, rect);
    }

    // 7. Leading-edge dot indicator ==========================================
    if (clampedProgress > 0.02 && clampedProgress < 0.995 && theme.showSparkles) {
      _drawLeadingDot(canvas, center, radius, clampedProgress);
    }

    // 8. Subtle glass highlight (minimal) ====================================
    if (theme.showGlassShine) {
      _drawGlassHighlight(canvas, center, radius);
    }
  }

  /// Builds a clean pie-slice path for the clockwise fill.
  /// Uses a smooth, barely-perceptible soft edge instead of cartoon waves.
  Path _buildClockwiseFillPath({
    required Offset center,
    required double radius,
    required double progress,
    required Rect rect,
  }) {
    final path = Path();
    if (progress >= 0.995) {
      path.addOval(rect);
      return path;
    }

    const startAngle = -pi / 2; // 12 o'clock
    final sweepAngle = 2 * pi * progress;
    final endAngle = startAngle + sweepAngle;

    path.moveTo(center.dx, center.dy);
    // Line up to 12 o'clock perimeter
    path.lineTo(center.dx, center.dy - radius);
    // Arc clockwise along perimeter to endAngle
    path.arcTo(rect, startAngle, sweepAngle, false);

    // Gentle softened spoke edge (very subtle organic feel, not wavy)
    const segments = 16;
    final cosEnd = cos(endAngle);
    final sinEnd = sin(endAngle);
    final normX = -sinEnd;
    final normY = cosEnd;

    for (int i = segments; i >= 0; i--) {
      final frac = i / segments;
      final r = radius * frac;

      // Very subtle bell-curve deviation — just enough to feel organic, not cartoonish
      final envelope = sin(frac * pi);
      final deviation = sin(frac * 3 * pi - animationValue * 2 * pi) * (0.8 * envelope);

      final px = center.dx + (r * cosEnd) + (normX * deviation);
      final py = center.dy + (r * sinEnd) + (normY * deviation);
      path.lineTo(px, py);
    }

    path.close();
    return path;
  }

  /// Draws a subtle travelling shimmer band across the filled area.
  void _drawShimmerSweep(Canvas canvas, Offset center, double radius, Rect rect) {
    // A single diagonal shimmer band that sweeps across the fill
    final shimmerAngle = animationValue * 2 * pi;
    final shimmerCenter = Offset(
      center.dx + radius * 0.3 * cos(shimmerAngle),
      center.dy + radius * 0.3 * sin(shimmerAngle),
    );

    final shimmerRect = Rect.fromCircle(center: shimmerCenter, radius: radius * 0.7);
    final shimmerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(shimmerRect);

    canvas.drawOval(shimmerRect, shimmerPaint);
  }

  /// Draws a clean, solid progress arc along the outer rim.
  void _drawProgressArc(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
    Rect rect,
  ) {
    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * progress;

    // Gradient from primary → secondary along the arc
    final arcPaint = Paint()
      ..shader = SweepGradient(
        center: Alignment.center,
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [
          theme.primaryColor.withValues(alpha: 0.3),
          theme.primaryColor,
          theme.secondaryColor,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
  }

  /// Draws a minimal leading-edge dot (replaces diamond star sparkles).
  void _drawLeadingDot(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
  ) {
    const startAngle = -pi / 2;
    final endAngle = startAngle + (2 * pi * progress);
    final tip = Offset(
      center.dx + radius * cos(endAngle),
      center.dy + radius * sin(endAngle),
    );

    // Soft glow behind the dot
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(tip, 3.5, glowPaint);

    // Crisp white dot
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(tip, 2.0, dotPaint);
  }

  /// Draws a very subtle glass highlight on the upper portion.
  void _drawGlassHighlight(Canvas canvas, Offset center, double radius) {
    final shineRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy - radius * 0.5),
      width: radius * 1.1,
      height: radius * 0.5,
    );
    final shinePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(shineRect);

    canvas.drawOval(shineRect, shinePaint);
  }

  @override
  bool shouldRepaint(covariant LiquidCircularPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animationValue != animationValue ||
        oldDelegate.theme != theme;
  }
}
