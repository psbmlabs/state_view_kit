import 'dart:math';
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';

const double kTau = 2 * pi;

/// Every painter draws into a canvas whose origin is the CENTER of a square
/// of side [s]. [t] loops 0..1. [a] is the main color, [b] the second one.
typedef SpinnerDraw = void Function(
    Canvas canvas, double s, double t, Color a, Color b);

/// Smooth 0 -> 1 -> 0 over one loop.
double tri(double t) => 0.5 - 0.5 * cos(kTau * t);

/// Wrapped phase (offset may be negative).
double ph(double t, double o) => (t + o) % 1.0;

Color mix(Color a, Color b, double f) => Color.lerp(a, b, f.clamp(0.0, 1.0))!;

/// Multiplies the color's alpha by [o].
Color op(Color c, double o) =>
    c.withValues(alpha: (c.a * o).clamp(0.0, 1.0));

Offset pol(double r, double ang) => Offset(r * cos(ang), r * sin(ang));

Color lighten(Color c, [double amount = 0.22]) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + amount).clamp(0.0, 0.95)).toColor();
}

Paint fillP(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint strokeP(Color c, double w, {StrokeCap cap = StrokeCap.round}) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = cap
  ..isAntiAlias = true;

/// A soft glowing ball with a tiny highlight.
void glowDot(Canvas c, Offset p, double r, Color color, {double glow = 1.0}) {
  if (r <= 0) return;
  if (glow > 0) {
    c.drawCircle(
      p,
      r * 1.9,
      Paint()
        ..color = op(color, 0.30 * glow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.9),
    );
  }
  c.drawCircle(p, r, fillP(color));
  c.drawCircle(
    p.translate(-r * 0.28, -r * 0.30),
    r * 0.30,
    fillP(Colors.white.withValues(alpha: 0.45 * color.a)),
  );
}

/// Arc whose tail fades out. The head is at `start + sweep` (clockwise).
void sweepArc(Canvas c, double radius, double start, double sweep, double w,
    Color color) {
  final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
  final f = (sweep / kTau).clamp(0.05, 0.9);
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true
    ..shader = SweepGradient(
      colors: [op(color, 0.0), color, op(color, 0.0), op(color, 0.0)],
      stops: [0.0, f, min(f + 0.03, 1.0), 1.0],
      transform: GradientRotation(start),
    ).createShader(rect);
  c.drawArc(rect, start, sweep, false, p);
}

/// Faint path + a bright comet running along it.
void tracePath(
  Canvas c,
  Path path,
  double t, {
  required Color a,
  required Color b,
  required double width,
  double frac = 0.3,
  bool wrap = true,
}) {
  c.drawPath(path, strokeP(op(a, 0.14), width));
  for (final m in path.computeMetrics()) {
    final len = m.length;
    final head = t * len;
    const slices = 16;
    for (int k = 0; k < slices; k++) {
      final f0 = k / slices;
      final f1 = (k + 1) / slices;
      final s0 = head - frac * len * (1 - f0);
      final s1 = head - frac * len * (1 - f1);
      final p = strokeP(op(mix(a, b, f1), f1), width, cap: StrokeCap.butt);
      _seg(c, m, s0, s1, wrap, p);
    }
    final tan = m.getTangentForOffset(head);
    if (tan != null) glowDot(c, tan.position, width * 0.75, b);
    break; // single contour
  }
}

void _seg(Canvas c, PathMetric m, double a0, double a1, bool wrap, Paint p) {
  final len = m.length;
  double s0 = a0;
  double s1 = a1;
  if (!wrap) {
    if (s1 <= 0) return;
    s0 = max(s0, 0.0);
    c.drawPath(m.extractPath(s0, s1), p);
    return;
  }
  if (s1 <= 0) {
    s0 += len;
    s1 += len;
  }
  if (s0 < 0) {
    c.drawPath(m.extractPath(s0 + len, len), p);
    c.drawPath(m.extractPath(0, s1), p);
  } else {
    c.drawPath(m.extractPath(s0, s1), p);
  }
}
