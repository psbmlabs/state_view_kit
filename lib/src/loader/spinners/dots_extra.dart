import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

void dotsSizedRing(Canvas c, double s, double t, Color a, Color b) {
  const n = 12;
  final rad = s * 0.36;
  final r0 = s * 0.065;
  for (int i = 0; i < n; i++) {
    final lead = ph(t, -i / n);
    final f = 1 - lead;
    c.drawCircle(pol(rad, -pi / 2 + i * kTau / n), r0 * (0.2 + 0.8 * f),
        fillP(mix(a, b, lead * 0.5)));
  }
}

void dotsFade(Canvas c, double s, double t, Color a, Color b) {
  final r0 = s * 0.085;
  for (int i = 0; i < 3; i++) {
    final k = tri(ph(t, -i * 0.2));
    glowDot(c, Offset((i - 1) * s * 0.24, 0), r0,
        op(mix(a, b, i / 2), 0.25 + 0.75 * k),
        glow: 0.5 * k);
  }
}

void dotsScale(Canvas c, double s, double t, Color a, Color b) {
  final r0 = s * 0.085;
  for (int i = 0; i < 3; i++) {
    final k = tri(ph(t, -i * 0.18));
    glowDot(c, Offset((i - 1) * s * 0.24, 0), r0 * (0.45 + 0.8 * k),
        mix(a, b, i / 2),
        glow: 0.4 * k);
  }
}

void dotsDiagonal(Canvas c, double s, double t, Color a, Color b) {
  final start = Offset(-s * 0.2, -s * 0.12);
  final end = Offset(s * 0.2, s * 0.12);
  for (int i = 0; i < 3; i++) {
    final base = Offset.lerp(start, end, i / 2)!;
    final y = -sin(kTau * (t - i * 0.15)) * s * 0.07;
    glowDot(c, base.translate(0, y), s * 0.07 * (0.75 + 0.25 * i / 2),
        mix(a, b, i / 2),
        glow: 0.5);
  }
}

void dotsStretch(Canvas c, double s, double t, Color a, Color b) {
  final r0 = s * 0.07;
  for (int i = 0; i < 3; i++) {
    final k = tri(ph(t, -i * 0.2));
    c.drawOval(
      Rect.fromCenter(
        center: Offset((i - 1) * s * 0.26, 0),
        width: r0 * 2 * (1 + 0.8 * k),
        height: r0 * 2 * (1 - 0.3 * k),
      ),
      fillP(mix(a, b, i / 2)),
    );
  }
}

void dotsSlide(Canvas c, double s, double t, Color a, Color b) {
  const n = 4;
  final gap = s * 0.2;
  final r0 = s * 0.065;
  final cursor = -0.4 + (n - 1 + 0.8) * tri(t);
  for (int i = 0; i < n; i++) {
    final k = max(0.0, 1 - (i - cursor).abs());
    glowDot(c, Offset((i - (n - 1) / 2) * gap, 0), r0 * (0.7 + 0.9 * k),
        mix(a, b, i / (n - 1)),
        glow: 0.6 * k);
  }
}

void dotsArc(Canvas c, double s, double t, Color a, Color b) {
  const n = 8;
  final rad = s * 0.36;
  final r0 = s * 0.05;
  for (int i = 0; i < n; i++) {
    final ang = pi * (0.12 + 0.76 * i / (n - 1));
    final lead = ph(t, -i / n);
    final p = pol(rad, ang).translate(0, -rad * 0.45);
    glowDot(c, p, r0, op(mix(a, b, lead), 0.15 + 0.85 * (1 - lead)),
        glow: 0.5 * (1 - lead));
  }
}

void dotsTail(Canvas c, double s, double t, Color a, Color b) {
  const n = 7;
  final rad = s * 0.34;
  final head = -pi / 2 + Curves.easeInOutSine.transform(t) * kTau;
  for (int j = n - 1; j >= 0; j--) {
    final f = 1 - j / n;
    glowDot(c, pol(rad, head - j * 0.28), s * 0.07 * (0.2 + 0.8 * f),
        op(mix(a, b, j / n), 0.3 + 0.7 * f),
        glow: 0.5 * f);
  }
}

void dotsCluster(Canvas c, double s, double t, Color a, Color b) {
  const n = 5;
  final rad = s * 0.18;
  for (int i = 0; i < n; i++) {
    final k = tri(ph(t, -i / n));
    glowDot(c, pol(rad, -pi / 2 + i * kTau / n), s * 0.07 * (0.45 + 0.65 * k),
        mix(a, b, i / (n - 1)),
        glow: 0.4 * k);
  }
}

void dotPulse(Canvas c, double s, double t, Color a, Color b) {
  final k = tri(t);
  c.drawCircle(Offset.zero, s * (0.12 + 0.3 * t), fillP(op(a, 0.28 * (1 - t))));
  glowDot(c, Offset.zero, s * 0.1 * (0.8 + 0.3 * k), a, glow: 0.8);
}

void dotsBlink(Canvas c, double s, double t, Color a, Color b) {
  for (int i = 0; i < 4; i++) {
    final k = tri(ph(t, -i * 0.14));
    final k2 = k * k;
    glowDot(c, Offset((i - 1.5) * s * 0.18, 0), s * 0.04 * (0.6 + 1.6 * k2),
        mix(a, b, i / 3),
        glow: 0.4 * k2);
  }
}

void dotsGridFade(Canvas c, double s, double t, Color a, Color b) {
  final gap = s * 0.26;
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      final k = tri(ph(t, -(i * 3 + j) * 0.11));
      final col = (i + j).isEven ? a : b;
      glowDot(c, Offset((i - 1) * gap, (j - 1) * gap), s * 0.06,
          op(col, 0.2 + 0.8 * k),
          glow: 0.3 * k);
    }
  }
}

void dotsPendulum(Canvas c, double s, double t, Color a, Color b) {
  const n = 5;
  final r0 = s * 0.065;
  final len = s * 0.45;
  final pivotY = -s * 0.3;
  final sw = sin(kTau * t);
  for (int i = 0; i < n; i++) {
    final x = (i - 2) * r0 * 2.05;
    double ang = 0.0;
    if (i == 0) ang = -0.75 * max(0.0, sw);
    if (i == n - 1) ang = 0.75 * max(0.0, -sw);
    final pos = Offset(x + len * sin(ang), pivotY + len * cos(ang));
    c.drawLine(Offset(x, pivotY), pos, strokeP(op(a, 0.35), s * 0.012));
    glowDot(c, pos, r0, mix(a, b, i / (n - 1)), glow: 0.4);
  }
}

void circlesRingFade(Canvas c, double s, double t, Color a, Color b) {
  const n = 8;
  final rad = s * 0.34;
  final r0 = s * 0.06;
  for (int i = 0; i < n; i++) {
    final lead = ph(t, -i / n);
    final f = max(0.0, 1 - lead * 2.5);
    final p = pol(rad, -pi / 2 + i * kTau / n);
    c.drawCircle(p, r0, strokeP(op(a, 0.55 + 0.45 * f), s * 0.018));
    if (f > 0) c.drawCircle(p, r0, fillP(op(mix(a, b, 1 - f), f)));
  }
}

void circlesTriad(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.2;
  final r0 = s * 0.075;
  final rot = Curves.easeInOutCubic.transform(t) * kTau / 3;
  for (int k = 0; k < 3; k++) {
    c.drawCircle(pol(rad, -pi / 2 + rot + k * kTau / 3), r0,
        strokeP(mix(a, b, k / 2), s * 0.03));
  }
}

void _gooey(Canvas c, double s, double d, double r, Color a, Color b) {
  final h = 2 * r * (1.15 - d / (3.4 * r)).clamp(0.0, 1.0);
  final paint = Paint()
    ..isAntiAlias = true
    ..shader = LinearGradient(colors: [a, b, a])
        .createShader(Rect.fromCenter(center: Offset.zero, width: d + 2 * r, height: 2 * r));
  c.drawCircle(Offset(-d / 2, 0), r, paint);
  c.drawCircle(Offset(d / 2, 0), r, paint);
  if (h > 0.5) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: d, height: h),
        Radius.circular(h / 2),
      ),
      paint,
    );
  }
}

void gooeyPair(Canvas c, double s, double t, Color a, Color b) {
  _gooey(c, s, s * (0.12 + 0.28 * tri(t)), s * 0.12, a, b);
}

void gooeyOrbit(Canvas c, double s, double t, Color a, Color b) {
  c.save();
  c.rotate(t * kTau);
  _gooey(c, s, s * (0.14 + 0.2 * tri((t * 2) % 1.0)), s * 0.11, a, b);
  c.restore();
}
