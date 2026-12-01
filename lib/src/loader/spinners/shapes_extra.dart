import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

RRect _sq(Offset center, double side, double radiusFactor) =>
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: side, height: side),
      Radius.circular(side * radiusFactor),
    );

void _glowRRect(Canvas c, RRect rr, Color col, double blur) {
  c.drawRRect(
    rr,
    Paint()
      ..color = op(col, 0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
  );
}

void blocks2x2(Canvas c, double s, double t, Color a, Color b) {
  const pos = [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)];
  final d = s * 0.14;
  for (int i = 0; i < 4; i++) {
    final k = tri(ph(t, -i * 0.15));
    c.drawRRect(_sq(pos[i] * d, s * 0.22 * (0.55 + 0.45 * k), 0.2),
        fillP(mix(a, b, i / 3)));
  }
}

void blocksPair(Canvas c, double s, double t, Color a, Color b) {
  const p0 = Offset(-1, -0.5);
  const p1 = Offset(1, 0.5);
  final d = s * 0.18;
  final e = Curves.easeInOutCubic.transform(tri(t));
  final lift = sin(e * pi) * s * 0.1;
  final o1 = Offset.lerp(p0, p1, e)! * d + Offset(0, -lift);
  final o2 = Offset.lerp(p1, p0, e)! * d + Offset(0, lift);
  c.drawRRect(_sq(o1, s * 0.24, 0.2), fillP(a));
  c.drawRRect(_sq(o2, s * 0.24, 0.2), fillP(b));
}

void blocksTriple(Canvas c, double s, double t, Color a, Color b) {
  const slots = [Offset(-1, -0.6), Offset(1, -0.6), Offset(0, 1.0)];
  final d = s * 0.2;
  final e = Curves.easeInOutCubic.transform(t);
  for (int i = 0; i < 3; i++) {
    final p = Offset.lerp(slots[i], slots[(i + 1) % 3], e)! * d;
    c.drawRRect(_sq(p, s * 0.24, 0.2), fillP(mix(a, b, i / 2)));
  }
}

void blocksStairs(Canvas c, double s, double t, Color a, Color b) {
  const pos = [
    Offset(-1, 1),
    Offset(0, 1),
    Offset(1, 1),
    Offset(0, 0),
    Offset(1, 0),
    Offset(1, -1),
  ];
  final d = s * 0.2;
  for (int i = 0; i < pos.length; i++) {
    final k = tri(ph(t, -i * 0.09));
    c.drawRRect(_sq(pos[i] * d, s * 0.17 * (0.5 + 0.5 * k), 0.2),
        fillP(mix(a, b, i / 5)));
  }
}

void blocksGridPulse(Canvas c, double s, double t, Color a, Color b) {
  final gap = s * 0.24;
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      final d = i + j;
      final k = 0.3 + 0.7 * (1 - tri(ph(t, -d * 0.12)));
      c.drawRRect(_sq(Offset((i - 1) * gap, (j - 1) * gap), s * 0.2 * k, 0.15),
          fillP(mix(a, b, d / 4)));
    }
  }
}

void squareSpin(Canvas c, double s, double t, Color a, Color b) {
  final side = s * 0.4;
  final rot = Curves.easeInOutCubic.transform(t) * pi / 2;
  final k = 0.85 + 0.15 * sin(t * kTau);
  c.save();
  c.rotate(rot);
  c.scale(k);
  final rr = _sq(Offset.zero, side, 0.12);
  _glowRRect(c, rr, a, side * 0.2);
  c.drawRRect(
    rr,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [b, a],
      ).createShader(rr.outerRect),
  );
  c.restore();
}

void diamondSpin(Canvas c, double s, double t, Color a, Color b) {
  final side = s * 0.34;
  final rot = pi / 4 + Curves.easeInOutCubic.transform(t) * pi / 2;
  c.save();
  c.rotate(rot);
  c.drawRRect(_sq(Offset.zero, side, 0.08), strokeP(a, s * 0.05));
  c.restore();
}

void pinwheel(Canvas c, double s, double t, Color a, Color b) {
  const n = 8;
  final rad = s * 0.2;
  c.save();
  c.rotate(t * kTau);
  for (int i = 0; i < n; i++) {
    c.save();
    c.rotate(i * kTau / n);
    c.drawArc(Rect.fromCircle(center: Offset(rad, 0), radius: rad), pi,
        pi * 0.95, false, strokeP(mix(a, b, i / (n - 1)), s * 0.06));
    c.restore();
  }
  c.restore();
}

void squareTrace(Canvas c, double s, double t, Color a, Color b) {
  final path = Path()
    ..addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.64, height: s * 0.64),
      Radius.circular(s * 0.04),
    ));
  tracePath(c, path, t, a: a, b: b, width: s * 0.07, frac: 0.3);
}

void squareBounce(Canvas c, double s, double t, Color a, Color b) {
  final side = s * 0.2;
  final floor = s * 0.32;
  final h = 4 * t * (1 - t);
  final y = floor - h * s * 0.5 - side / 2;
  c.drawOval(
    Rect.fromCenter(
        center: Offset(0, floor + side * 0.1),
        width: side * 1.4 * (1 - 0.5 * h),
        height: side * 0.25),
    fillP(op(a, 0.22 * (1 - 0.6 * h))),
  );
  c.save();
  c.translate(0, y);
  c.rotate(Curves.easeInOut.transform(t) * pi / 2);
  final rr = _sq(Offset.zero, side, 0.15);
  _glowRRect(c, rr, a, side * 0.3);
  c.drawRRect(
    rr,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [b, a],
      ).createShader(rr.outerRect),
  );
  c.restore();
}

void plusSpin(Canvas c, double s, double t, Color a, Color b) {
  final len = s * 0.5;
  final w = s * 0.12;
  final rot = Curves.easeInOutCubic.transform(t) * pi / 2;
  final k = 0.85 + 0.15 * sin(t * kTau);
  c.save();
  c.rotate(rot);
  c.scale(k);
  final h = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: len, height: w),
      Radius.circular(w / 2));
  final v = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: w, height: len),
      Radius.circular(w / 2));
  c.drawRRect(h, fillP(a));
  c.drawRRect(v, fillP(a));
  c.drawCircle(Offset.zero, w * 0.55, fillP(b));
  c.restore();
}
