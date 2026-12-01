import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

void arcThin(Canvas c, double s, double t, Color a, Color b) {
  sweepArc(c, s * 0.38, -pi / 2 + t * kTau, kTau * 0.28, s * 0.035, a);
}

void arcThick(Canvas c, double s, double t, Color a, Color b) {
  sweepArc(c, s * 0.34, -pi / 2 + t * kTau, kTau * 0.30, s * 0.13, a);
}

void ringTrack(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.36;
  final w = s * 0.085;
  c.drawCircle(Offset.zero, rad, strokeP(op(a, 0.22), w));
  c.drawArc(Rect.fromCircle(center: Offset.zero, radius: rad),
      -pi / 2 + t * kTau, kTau * 0.35, false, strokeP(a, w));
}

void ringOpen(Canvas c, double s, double t, Color a, Color b) {
  c.drawArc(Rect.fromCircle(center: Offset.zero, radius: s * 0.34),
      -pi / 2 + t * kTau, kTau * 0.75, false, strokeP(a, s * 0.1));
}

void ringHalf(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.36;
  final w = s * 0.085;
  final e = Curves.easeInOutCubic.transform(t);
  c.drawCircle(Offset.zero, rad, strokeP(op(a, 0.22), w));
  c.drawArc(Rect.fromCircle(center: Offset.zero, radius: rad),
      -pi / 2 + e * kTau, kTau * 0.5, false, strokeP(a, w));
}

void ringFade(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.36;
  final rect = Rect.fromCircle(center: Offset.zero, radius: rad);
  c.drawCircle(
    Offset.zero,
    rad,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.085
      ..isAntiAlias = true
      ..shader = SweepGradient(
        colors: [op(a, 0.12), a],
        transform: GradientRotation(t * kTau - pi / 2),
      ).createShader(rect),
  );
}

void ringDot(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.36;
  final e = Curves.easeInOutCubic.transform(t);
  c.drawCircle(Offset.zero, rad, strokeP(op(a, 0.3), s * 0.035));
  glowDot(c, pol(rad, -pi / 2 + e * kTau), s * 0.05, b);
}

void arcsTwin(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.035;
  sweepArc(c, s * 0.40, -pi / 2 + t * kTau, kTau * 0.7, w, a);
  c.save();
  c.scale(-1, 1);
  sweepArc(c, s * 0.26, -pi / 2 + t * kTau * 2, kTau * 0.5, w, b);
  c.restore();
}

void spiralArcs(Canvas c, double s, double t, Color a, Color b) {
  const radii = [0.40, 0.30, 0.20];
  const sweeps = [0.62, 0.52, 0.42];
  const speeds = [1.0, 2.0, 3.0];
  for (int i = 0; i < 3; i++) {
    sweepArc(c, s * radii[i], -pi / 2 + t * kTau * speeds[i], kTau * sweeps[i],
        s * 0.045, mix(a, b, i / 2));
  }
}

void ringsConcentric(Canvas c, double s, double t, Color a, Color b) {
  for (int i = 0; i < 6; i++) {
    final k = tri(ph(t, -i * 0.12));
    c.drawCircle(Offset.zero, s * (0.07 + 0.07 * i),
        strokeP(op(mix(a, b, i / 5), 0.2 + 0.8 * k), s * 0.014));
  }
}

void target(Canvas c, double s, double t, Color a, Color b) {
  final k = tri(t);
  c.drawCircle(Offset.zero, s * 0.38, strokeP(op(a, 0.5), s * 0.015));
  c.drawCircle(
      Offset.zero, s * 0.2 * (0.85 + 0.3 * k), strokeP(op(b, 0.7), s * 0.02));
  glowDot(c, Offset.zero, s * 0.055, a, glow: 0.7);
}

void ringGlow(Canvas c, double s, double t, Color a, Color b) {
  final k = tri(t);
  final r = s * 0.2 * (0.85 + 0.15 * k);
  c.drawCircle(Offset.zero, r * 1.45, fillP(op(a, 0.16)));
  c.drawCircle(Offset.zero, r * 1.2, fillP(op(a, 0.22)));
  c.drawCircle(Offset.zero, r, fillP(op(mix(a, b, 0.3), 0.7)));
}

void ringOutline(Canvas c, double s, double t, Color a, Color b) {
  final k = tri(t);
  final rad = s * 0.3 * (0.85 + 0.15 * k);
  c.drawCircle(Offset.zero, rad * 1.25, strokeP(op(a, 0.18 * (1 - k)), s * 0.06));
  c.drawCircle(Offset.zero, rad, strokeP(op(a, 0.45 + 0.45 * k), s * 0.025));
}

void barcodeRing(Canvas c, double s, double t, Color a, Color b) {
  const n = 14;
  const step = kTau / n;
  final rect = Rect.fromCircle(center: Offset.zero, radius: s * 0.40);
  final rot = t * step;
  for (int i = 0; i < n; i++) {
    c.drawArc(rect, -pi / 2 + rot + i * step - step * 0.3, step * 0.6, false,
        strokeP(a, s * 0.03));
  }
  for (int i = 0; i < 6; i++) {
    final k = tri(ph(t, -i * 0.12));
    final h = s * (0.1 + 0.28 * k);
    final x = (i - 2.5) * s * 0.06;
    c.drawLine(Offset(x, -h / 2), Offset(x, h / 2),
        strokeP(mix(a, b, i / 5), s * 0.03));
  }
}

void ringDashArc(Canvas c, double s, double t, Color a, Color b) {
  const n = 12;
  const step = kTau / n;
  final rect = Rect.fromCircle(center: Offset.zero, radius: s * 0.36);
  for (int i = 0; i < n; i++) {
    final lead = ph(t, -i / n);
    final al = 0.2 + 0.8 * max(0.0, 1 - lead * 1.6);
    c.drawArc(rect, -pi / 2 + i * step - step * 0.35, step * 0.7, false,
        strokeP(op(mix(a, b, lead), al), s * 0.07));
  }
}

void ringWobble(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.34;
  const steps = 90;
  final path = Path();
  for (int k = 0; k <= steps; k++) {
    final th = k / steps * kTau;
    final r = rad *
        (1 + 0.10 * sin(3 * th + t * kTau) + 0.05 * sin(5 * th - 2 * t * kTau));
    final p = pol(r, th);
    if (k == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  c.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.06
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..shader = SweepGradient(
        colors: [a, b, a],
        transform: GradientRotation(t * kTau),
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: rad * 1.2)),
  );
}
