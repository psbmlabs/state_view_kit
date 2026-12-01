import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

double _g2(double u, double m, double w) {
  final x = (u - m) / w;
  return exp(-x * x);
}

Path _ecg(double s) {
  const n = 90;
  final w = s * 0.84;
  final path = Path();
  for (int i = 0; i < n; i++) {
    final u = i / (n - 1);
    final yn = 0.10 * _g2(u, 0.18, 0.04) -
        0.12 * _g2(u, 0.37, 0.012) +
        0.55 * _g2(u, 0.42, 0.014) -
        0.20 * _g2(u, 0.47, 0.014) +
        0.16 * _g2(u, 0.70, 0.05);
    final x = -w / 2 + u * w;
    final y = -yn * s * 0.55;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path;
}

void ecgSoft(Canvas c, double s, double t, Color a, Color b) {
  final lo = (t - 0.25).clamp(0.0, 1.0);
  final hi = (t + 0.25).clamp(0.0, 1.0);
  final rect = Rect.fromLTWH(-s * 0.42, -s * 0.3, s * 0.84, s * 0.6);
  c.drawPath(
    _ecg(s),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..shader = LinearGradient(
        colors: [op(a, 0.12), op(a, 0.12), b, op(a, 0.12), op(a, 0.12)],
        stops: [0.0, lo, t, hi, 1.0],
      ).createShader(rect),
  );
}

Path _hp(double sc) {
  final p = Path();
  for (int k = 0; k <= 100; k++) {
    final th = k / 100 * kTau;
    final sn = sin(th);
    final x = 16 * sn * sn * sn;
    final y = -(13 * cos(th) - 5 * cos(2 * th) - 2 * cos(3 * th) - cos(4 * th));
    if (k == 0) {
      p.moveTo(x * sc, y * sc);
    } else {
      p.lineTo(x * sc, y * sc);
    }
  }
  return p..close();
}

void heartsRow(Canvas c, double s, double t, Color a, Color b) {
  for (int i = 0; i < 3; i++) {
    final k = 1 + 0.35 * tri(ph(t, -i * 0.2));
    final path = _hp(s * 0.0075 * k).shift(Offset((i - 1) * s * 0.28, 0));
    final col = mix(a, b, i / 2);
    c.drawPath(
      path,
      Paint()
        ..color = op(col, 0.4)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
    );
    c.drawPath(path, fillP(col));
  }
}

double _stp(double p) => p < 0.3 ? p / 0.3 : max(0.0, 1 - (p - 0.3) / 0.5);

void wifiSolid(Canvas c, double s, double t, Color a, Color b) {
  final origin = Offset(0, s * 0.22);
  const radii = [0.14, 0.27, 0.40];
  for (int i = 0; i < 3; i++) {
    final k = _stp(ph(t, -i * 0.2));
    c.drawArc(
      Rect.fromCircle(center: origin, radius: s * radii[i]),
      -pi * 0.75,
      pi * 0.5,
      false,
      strokeP(op(mix(a, b, i / 2), 0.18 + 0.82 * k), s * 0.1,
          cap: StrokeCap.butt),
    );
  }
  glowDot(c, origin, s * 0.05, a, glow: 0.5);
}

void clockSimple(Canvas c, double s, double t, Color a, Color b) {
  final rad = s * 0.40;
  c.drawCircle(Offset.zero, rad, strokeP(a, s * 0.05));
  final minAng = -pi / 2 + t * kTau * 2;
  final hourAng = -pi / 2 + t * kTau;
  c.drawLine(Offset.zero, pol(rad * 0.5, hourAng), strokeP(b, s * 0.05));
  c.drawLine(Offset.zero, pol(rad * 0.72, minAng), strokeP(a, s * 0.04));
  c.drawCircle(Offset.zero, s * 0.03, fillP(a));
}
