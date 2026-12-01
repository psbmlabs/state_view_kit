import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

void dotsBounce(Canvas c, double s, double t, Color a, Color b) {
  final r0 = s * 0.085;
  for (int i = 0; i < 3; i++) {
    final p = ph(t, -i * 0.12);
    final h = p < 0.6 ? sin(p / 0.6 * pi) : 0.0;
    final x = (i - 1) * s * 0.26;
    final base = s * 0.16;
    final y = base - h * s * 0.32;
    final sq = (1 - h) * 0.28;
    final col = mix(a, b, i / 2);
    c.drawOval(
      Rect.fromCenter(
        center: Offset(x, base + r0 * 1.3),
        width: r0 * 2 * (1 - h * 0.5),
        height: r0 * 0.5,
      ),
      fillP(op(a, 0.18 * (1 - h))),
    );
    c.drawOval(
      Rect.fromCenter(
        center: Offset(x, y),
        width: r0 * 2 * (1 + sq),
        height: r0 * 2 * (1 - sq),
      ),
      fillP(col),
    );
    c.drawCircle(Offset(x - r0 * 0.3, y - r0 * 0.35), r0 * 0.28,
        fillP(Colors.white.withValues(alpha: 0.4)));
  }
}

void dotsWave(Canvas c, double s, double t, Color a, Color b) {
  const n = 5;
  final r0 = s * 0.065;
  final gap = s * 0.17;
  for (int i = 0; i < n; i++) {
    final p = ph(t, -i * 0.1);
    final y = -sin(p * kTau) * s * 0.16;
    final k = 0.75 + 0.35 * tri(p);
    glowDot(c, Offset((i - (n - 1) / 2) * gap, y), r0 * k,
        mix(a, b, i / (n - 1)),
        glow: 0.6);
  }
}

void dotsOrbit(Canvas c, double s, double t, Color a, Color b) {
  const n = 8;
  final R = s * 0.34;
  final r0 = s * 0.07;
  for (int i = 0; i < n; i++) {
    final ang = -pi / 2 + i * kTau / n;
    final lead = ph(t, -i / n);
    final f = 1 - lead;
    glowDot(c, pol(R, ang), r0 * (0.45 + 0.55 * f),
        op(mix(a, b, lead), 0.2 + 0.8 * f),
        glow: 0.8 * f);
  }
}

void dotsRingPulse(Canvas c, double s, double t, Color a, Color b) {
  const n = 12;
  final R = s * 0.36;
  final r0 = s * 0.055;
  for (int i = 0; i < n; i++) {
    final k = tri(ph(t, -i / n));
    final ang = -pi / 2 + i * kTau / n;
    glowDot(c, pol(R, ang), r0 * (0.35 + 0.75 * k), mix(a, b, k),
        glow: 0.5 * k);
  }
}

void dotsTriangle(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.30;
  final r0 = s * 0.075;
  final rot = Curves.easeInOutCubic.transform(t) * kTau / 3;
  final pts = [
    for (int k = 0; k < 3; k++) pol(R, -pi / 2 + rot + k * kTau / 3)
  ];
  final path = Path()
    ..moveTo(pts[0].dx, pts[0].dy)
    ..lineTo(pts[1].dx, pts[1].dy)
    ..lineTo(pts[2].dx, pts[2].dy)
    ..close();
  c.drawPath(path, strokeP(op(a, 0.2), s * 0.02));
  for (int k = 0; k < 3; k++) {
    glowDot(c, pts[k], r0 * (1 + 0.12 * sin(t * kTau + k)), mix(a, b, k / 2));
  }
}

void dotsSwap(Canvas c, double s, double t, Color a, Color b) {
  final rx = s * 0.30;
  final ry = s * 0.12;
  final r0 = s * 0.085;
  final th = t * kTau;
  final dots = <(double, Color, double)>[
    (sin(th), a, th),
    (-sin(th), b, th + pi),
  ]..sort((x, y) => x.$1.compareTo(y.$1));
  for (final d in dots) {
    final ang = d.$3;
    glowDot(c, Offset(cos(ang) * rx, sin(ang) * ry), r0 * (0.75 + 0.25 * d.$1),
        d.$2);
  }
}

void dotsGrid(Canvas c, double s, double t, Color a, Color b) {
  final gap = s * 0.26;
  final r0 = s * 0.075;
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      final d = i + j;
      final k = tri(ph(t, -d * 0.12));
      glowDot(c, Offset((i - 1) * gap, (j - 1) * gap), r0 * (0.3 + 0.7 * k),
          mix(a, b, d / 4),
          glow: 0.4 * k);
    }
  }
}

void dotsSpiral(Canvas c, double s, double t, Color a, Color b) {
  const n = 26;
  const golden = 2.399963;
  final R = s * 0.42;
  final base = s * 0.042;
  final rot = t * kTau;
  for (int i = 0; i < n; i++) {
    final f = (i + 1) / n;
    final k = tri(ph(t, -i / n));
    glowDot(c, pol(R * sqrt(f), i * golden + rot),
        base * (0.35 + 0.85 * k) * (0.6 + 0.6 * f), mix(a, b, f),
        glow: 0.3 * k);
  }
}
