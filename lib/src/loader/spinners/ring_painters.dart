import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

void ringArc(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.38;
  final w = s * 0.09;
  c.drawCircle(Offset.zero, R, strokeP(op(a, 0.14), w));
  final start = -pi / 2 + t * kTau;
  final sweep = kTau * (0.18 + 0.52 * tri(t));
  sweepArc(c, R, start, sweep, w, a);
  glowDot(c, pol(R, start + sweep), w * 0.62, b, glow: 0.8);
}

void ringDual(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.07;
  sweepArc(c, s * 0.40, -pi / 2 + t * kTau, kTau * 0.55, w, a);
  c.save();
  c.scale(-1, 1);
  sweepArc(c, s * 0.27, -pi / 2 + t * kTau * 2, kTau * 0.5, w, b);
  c.restore();
}

void ringTriple(Canvas c, double s, double t, Color a, Color b) {
  const radii = [0.40, 0.30, 0.20];
  const speeds = [1.0, 2.0, 3.0];
  const sweeps = [0.45, 0.40, 0.35];
  final w = s * 0.055;
  for (int i = 0; i < 3; i++) {
    c.save();
    if (i == 1) c.scale(-1, 1);
    sweepArc(c, s * radii[i], -pi / 2 + t * kTau * speeds[i], kTau * sweeps[i],
        w, mix(a, b, i / 2));
    c.restore();
  }
}

void ringSweep(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.38;
  final w = s * 0.085;
  final rect = Rect.fromCircle(center: Offset.zero, radius: R);
  c.drawCircle(
    Offset.zero,
    R,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..isAntiAlias = true
      ..shader = SweepGradient(
        colors: [op(a, 0.03), mix(a, b, 0.5), b],
        stops: const [0.0, 0.7, 1.0],
        transform: GradientRotation(t * kTau - pi / 2),
      ).createShader(rect),
  );
  glowDot(c, pol(R, t * kTau - pi / 2), w * 0.55, b, glow: 0.9);
}

void ringRipple(Canvas c, double s, double t, Color a, Color b) {
  for (int i = 0; i < 3; i++) {
    final p = ph(t, -i / 3.0);
    final rad = s * 0.46 * (0.12 + 0.88 * p);
    c.drawCircle(Offset.zero, rad,
        strokeP(op(mix(a, b, p), 0.9 * (1 - p)), s * 0.05 * (1 - 0.6 * p)));
  }
  glowDot(c, Offset.zero, s * 0.06 * (1 + 0.15 * tri(t)), a, glow: 0.8);
}

void ringBreath(Canvas c, double s, double t, Color a, Color b) {
  final k = tri(t);
  final k2 = tri(ph(t, 0.5));
  final R = s * (0.22 + 0.16 * k);
  final r2 = s * (0.22 + 0.16 * k2);
  final glow = Rect.fromCircle(center: Offset.zero, radius: R);
  c.drawCircle(
    Offset.zero,
    R * 0.95,
    Paint()
      ..shader = RadialGradient(colors: [op(b, 0.45), op(a, 0.0)])
          .createShader(glow),
  );
  c.drawCircle(Offset.zero, r2, strokeP(op(b, 0.5), s * 0.03));
  c.drawCircle(Offset.zero, R, strokeP(op(a, 0.95), s * 0.06));
}

void ringDash(Canvas c, double s, double t, Color a, Color b) {
  const n = 16;
  final R = s * 0.38;
  final w = s * 0.06;
  const step = kTau / n;
  final rect = Rect.fromCircle(center: Offset.zero, radius: R);
  for (int i = 0; i < n; i++) {
    final k = tri(ph(t, -i / n));
    final sw = step * (0.25 + 0.5 * k);
    final st = -pi / 2 + i * step - sw / 2;
    c.drawArc(rect, st, sw, false,
        strokeP(op(mix(a, b, k), 0.3 + 0.7 * k), w));
  }
}

void ringComet(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.38;
  final w = s * 0.075;
  final head = -pi / 2 + Curves.easeInOutSine.transform(t) * kTau;
  c.drawCircle(Offset.zero, R, strokeP(op(a, 0.12), w));
  const sweep = kTau * 0.72;
  sweepArc(c, R, head - sweep, sweep, w, a);
  glowDot(c, pol(R, head), w * 0.85, b, glow: 1.2);
}

void ringHalo(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.40;
  c.drawCircle(
    Offset.zero,
    R,
    Paint()
      ..color = op(a, 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
  );
  c.drawCircle(Offset.zero, R, strokeP(op(a, 0.18), s * 0.035));
  sweepArc(c, R, -pi / 2 + t * kTau, kTau * 0.3, s * 0.06, a);

  final r = s * (0.15 + 0.03 * tri(t));
  final orbRect = Rect.fromCircle(center: Offset.zero, radius: r);
  c.drawCircle(
    Offset.zero,
    r * 1.5,
    Paint()
      ..color = op(a, 0.28)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.6),
  );
  c.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        colors: [b, a],
      ).createShader(orbRect),
  );
  glowDot(c, pol(s * 0.27, -pi / 2 - t * kTau * 2), s * 0.03, b, glow: 0.6);
}
