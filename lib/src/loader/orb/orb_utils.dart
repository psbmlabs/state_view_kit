import 'dart:math';
import 'package:flutter/material.dart';
import 'orb_theme.dart';

/// The center text, limited to 2 characters.
String orbText(OrbTheme theme) => theme.letter.characters.take(2).toString();

/// A laid-out [TextPainter] for the center text.
TextPainter orbLetter(OrbTheme theme, double radius, Color color,
    {List<Shadow>? shadows}) {
  final text = orbText(theme);
  final two = text.characters.length > 1;
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: two ? radius * 0.80 : radius * 1.05,
        fontWeight: FontWeight.w800,
        letterSpacing: two ? 1.0 : 0.0,
        height: 1.0,
        color: color,
        shadows: shadows,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
}

/// Soft glow + glass bowl background.
void drawOrbBase(
    Canvas canvas, Offset center, double r, Rect rect, OrbTheme theme) {
  canvas.drawCircle(
    center,
    r + 1,
    Paint()
      ..color = theme.primaryColor.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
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
}

/// Upper-left glass crescent + tiny specular dot.
void drawGlassShine(Canvas canvas, Offset center, double r) {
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
  canvas.drawCircle(
    Offset(center.dx - r * 0.50, center.dy - r * 0.50),
    r * 0.045,
    Paint()..color = Colors.white.withValues(alpha: 0.55),
  );
}

/// Thin glass rim.
void drawOrbRim(
    Canvas canvas, Offset center, double r, Rect rect, OrbTheme theme) {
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

/// Radius used by both orb painters.
double orbRadius(Size size) => (min(size.width, size.height) / 2) - 4.0;
