import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

RRect _pillX(Rect r) =>
    RRect.fromRectAndRadius(r, Radius.circular(min(r.width, r.height) / 2));

void barsGrow(Canvas c, double s, double t, Color a, Color b) {
  const phases = [0.0, 0.2, 0.45, 0.7];
  final w = s * 0.13;
  final gap = s * 0.2;
  final base = s * 0.34;
  for (int i = 0; i < 4; i++) {
    final k = tri(ph(t, -phases[i]));
    final h = s * (0.15 + 0.5 * k);
    final rect = Rect.fromLTWH((i - 1.5) * gap - w / 2, base - h, w, h);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(w * 0.3)),
      Paint()
        ..isAntiAlias = true
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [b, a],
        ).createShader(rect),
    );
  }
}

void barsThin(Canvas c, double s, double t, Color a, Color b) {
  const n = 7;
  final w = s * 0.035;
  final gap = s * 0.105;
  for (int i = 0; i < n; i++) {
    final h = s * (0.2 + 0.55 * tri(ph(t, -i * 0.09)));
    c.drawRRect(
      _pillX(Rect.fromCenter(
          center: Offset((i - (n - 1) / 2) * gap, 0), width: w, height: h)),
      fillP(mix(a, b, i / (n - 1))),
    );
  }
}

void barsRects(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.17;
  final gap = s * 0.22;
  for (int i = 0; i < 3; i++) {
    final k = tri(ph(t, -i * 0.2));
    final h = s * (0.22 + 0.4 * k);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset((i - 1) * gap, 0), width: w, height: h),
        Radius.circular(w * 0.15),
      ),
      fillP(op(mix(a, b, i / 2), 0.55 + 0.45 * k)),
    );
  }
}

void barsAudio(Canvas c, double s, double t, Color a, Color b) {
  const n = 9;
  final w = s * 0.04;
  final gap = s * 0.085;
  for (int i = 0; i < n; i++) {
    final m = sin(kTau * (t + i * 0.31)).abs() * 0.6 +
        sin(kTau * (2 * t + i * 0.17)).abs() * 0.4;
    final h = s * (0.1 + 0.5 * m);
    c.drawRRect(
      _pillX(Rect.fromCenter(
          center: Offset((i - (n - 1) / 2) * gap, 0), width: w, height: h)),
      fillP(mix(a, b, i / (n - 1))),
    );
  }
}

void barsJump(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.07;
  for (int i = 0; i < 3; i++) {
    final y = -max(0.0, sin(kTau * (t - i * 0.2))) * s * 0.2;
    c.drawRRect(
      _pillX(Rect.fromCenter(
          center: Offset((i - 1) * s * 0.16, y + s * 0.08), width: w, height: s * 0.22)),
      fillP(mix(a, b, i / 2)),
    );
  }
}

void barsSlide(Canvas c, double s, double t, Color a, Color b) {
  final e = Curves.easeInOutSine.transform(tri(t));
  final x = (e - 0.5) * s * 0.5;
  final w = s * (0.1 + 0.14 * sin(kTau * t).abs());
  c.drawRRect(
    _pillX(Rect.fromCenter(center: Offset.zero, width: s * 0.7, height: s * 0.07)),
    fillP(op(a, 0.14)),
  );
  final rect = Rect.fromCenter(center: Offset(x, 0), width: w, height: s * 0.07);
  c.drawRRect(
    _pillX(rect),
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(colors: [a, b]).createShader(rect),
  );
}

void spokesThick(Canvas c, double s, double t, Color a, Color b) {
  const n = 12;
  final r1 = s * 0.2;
  final r2 = s * 0.42;
  final w = s * 0.085;
  for (int i = 0; i < n; i++) {
    final ang = -pi / 2 + i * kTau / n;
    final lead = ph(t, -i / n);
    c.drawLine(pol(r1, ang), pol(r2, ang),
        strokeP(op(mix(a, b, lead * 0.5), 0.15 + 0.85 * (1 - lead)), w));
  }
}

void lineGrow(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.7 * t;
  c.drawLine(Offset(-w / 2, 0), Offset(w / 2, 0),
      strokeP(op(mix(a, b, t), 1 - t * 0.9), s * 0.04));
}

void dashesBlink(Canvas c, double s, double t, Color a, Color b) {
  for (int i = 0; i < 3; i++) {
    final k = tri(ph(t, -i * 0.2));
    final x = (i - 1) * s * 0.2;
    c.drawLine(Offset(x - s * 0.05, 0), Offset(x + s * 0.05, 0),
        strokeP(op(mix(a, b, i / 2), 0.2 + 0.8 * k), s * 0.03));
  }
}
