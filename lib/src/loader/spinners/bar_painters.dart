import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

RRect _pill(Rect r) => RRect.fromRectAndRadius(
    r, Radius.circular(min(r.width, r.height) / 2));

void barsEqualizer(Canvas c, double s, double t, Color a, Color b) {
  const phases = [0.0, 0.25, 0.55, 0.15, 0.7];
  final w = s * 0.095;
  final gap = s * 0.15;
  for (int i = 0; i < 5; i++) {
    final k = tri(ph(t, -phases[i]));
    final h = s * (0.16 + 0.5 * k);
    final rect = Rect.fromCenter(center: Offset((i - 2) * gap, 0), width: w, height: h);
    c.drawRRect(
      _pill(rect),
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

void barsFade(Canvas c, double s, double t, Color a, Color b) {
  const n = 12;
  final r1 = s * 0.20;
  final r2 = s * 0.42;
  final w = s * 0.065;
  for (int i = 0; i < n; i++) {
    final ang = -pi / 2 + i * kTau / n;
    final lead = ph(t, -i / n);
    final al = 0.12 + 0.88 * (1 - lead);
    c.drawLine(pol(r1, ang), pol(r2, ang),
        strokeP(op(mix(a, b, lead * 0.6), al), w));
  }
}

void barsWave(Canvas c, double s, double t, Color a, Color b) {
  final h = s * 0.085;
  final gap = s * 0.15;
  for (int i = 0; i < 5; i++) {
    final k = tri(ph(t, -i * 0.12));
    final len = s * (0.22 + 0.56 * k);
    final rect = Rect.fromCenter(
        center: Offset(0, (i - 2) * gap), width: len, height: h);
    c.drawRRect(_pill(rect), fillP(op(mix(a, b, i / 4), 0.45 + 0.55 * k)));
  }
}

void barsMiddle(Canvas c, double s, double t, Color a, Color b) {
  const n = 9;
  final gap = s * 0.095;
  final w = s * 0.05;
  for (int i = 0; i < n; i++) {
    final env = sin(pi * (i + 1) / (n + 1));
    final k = 0.25 + 0.75 * tri(ph(t, -i * 0.07));
    final h = s * 0.7 * env * k;
    final rect = Rect.fromCenter(
        center: Offset((i - (n - 1) / 2) * gap, 0), width: w, height: max(h, w));
    c.drawRRect(_pill(rect), fillP(mix(a, b, i / (n - 1))));
  }
}

void barsProgress(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.84;
  final h = s * 0.11;
  final track = _pill(Rect.fromCenter(center: Offset.zero, width: w, height: h));
  c.drawRRect(track, fillP(op(a, 0.16)));
  c.save();
  c.clipRRect(track);
  final seg = w * 0.38;
  final x = -w / 2 - seg + (w + seg) * Curves.easeInOutSine.transform(t);
  final rect = Rect.fromLTWH(x, -h / 2, seg, h);
  c.drawRRect(
    _pill(rect),
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(colors: [op(a, 0.0), a, b]).createShader(rect),
  );
  c.restore();
}

void barsStagger(Canvas c, double s, double t, Color a, Color b) {
  final w = s * 0.13;
  final hgt = s * 0.34;
  final gap = s * 0.22;
  for (int i = 0; i < 3; i++) {
    final y = sin(kTau * (t - i * 0.16)) * s * 0.16;
    final rect = Rect.fromCenter(center: Offset((i - 1) * gap, y), width: w, height: hgt);
    final col = mix(a, b, i / 2);
    c.drawRRect(
      _pill(rect.inflate(w * 0.1)),
      Paint()
        ..color = op(col, 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.5),
    );
    c.drawRRect(_pill(rect), fillP(col));
  }
}
