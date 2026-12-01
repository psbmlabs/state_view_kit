import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

Path _heart(double sc) {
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

void heartBeat(Canvas c, double s, double t, Color a, Color b) {
  final u1 = (t - 0.12) / 0.05;
  final u2 = (t - 0.30) / 0.06;
  final k = 1 + 0.16 * exp(-u1 * u1) + 0.10 * exp(-u2 * u2);
  final path = _heart(s * 0.0135 * k).shift(Offset(0, s * 0.03));
  c.drawPath(
    path,
    Paint()
      ..color = op(a, 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.05 * k),
  );
  final bounds = path.getBounds();
  c.drawPath(
    path,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [b, a],
      ).createShader(bounds),
  );
  c.drawOval(
    Rect.fromCenter(
        center: Offset(-s * 0.13 * k, -s * 0.10 * k),
        width: s * 0.09,
        height: s * 0.05),
    fillP(Colors.white.withValues(alpha: 0.35)),
  );
}

double _step(double p) => p < 0.3 ? p / 0.3 : max(0.0, 1 - (p - 0.3) / 0.5);

void wifiFade(Canvas c, double s, double t, Color a, Color b) {
  final origin = Offset(0, s * 0.20);
  const radii = [0.16, 0.30, 0.44];
  for (int i = 0; i < 3; i++) {
    final k = _step(ph(t, -i * 0.2));
    c.drawArc(
      Rect.fromCircle(center: origin, radius: s * radii[i]),
      -pi * 0.75,
      pi * 0.5,
      false,
      strokeP(op(mix(a, b, i / 2), 0.15 + 0.85 * k), s * 0.07),
    );
  }
  glowDot(c, origin, s * 0.045, a, glow: 0.6);
}

double _g(double u, double m, double w) {
  final x = (u - m) / w;
  return exp(-x * x);
}

void ecgPulse(Canvas c, double s, double t, Color a, Color b) {
  const n = 90;
  final w = s * 0.84;
  final path = Path();
  for (int i = 0; i < n; i++) {
    final u = i / (n - 1);
    final yn = 0.10 * _g(u, 0.18, 0.04) -
        0.12 * _g(u, 0.37, 0.012) +
        0.55 * _g(u, 0.42, 0.014) -
        0.20 * _g(u, 0.47, 0.014) +
        0.16 * _g(u, 0.70, 0.05);
    final x = -w / 2 + u * w;
    final y = -yn * s * 0.55;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  tracePath(c, path, t, a: a, b: b, width: s * 0.055, frac: 0.35, wrap: false);
}

Path _gear(int teeth, double ro, double ri, double hole) {
  final p = Path()..fillType = PathFillType.evenOdd;
  final step = kTau / teeth;
  for (int k = 0; k < teeth; k++) {
    final a0 = k * step;
    final pts = [
      pol(ri, a0),
      pol(ro, a0 + 0.12 * step),
      pol(ro, a0 + 0.38 * step),
      pol(ri, a0 + 0.50 * step),
    ];
    for (int j = 0; j < pts.length; j++) {
      if (k == 0 && j == 0) {
        p.moveTo(pts[j].dx, pts[j].dy);
      } else {
        p.lineTo(pts[j].dx, pts[j].dy);
      }
    }
  }
  p.close();
  p.addOval(Rect.fromCircle(center: Offset.zero, radius: hole));
  return p;
}

void _drawGear(Canvas c, Path gear, Offset at, double rot, Color col, Color col2) {
  c.save();
  c.translate(at.dx, at.dy);
  c.rotate(rot);
  final bounds = gear.getBounds();
  c.drawPath(
    gear,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [col2, col],
      ).createShader(bounds),
  );
  c.restore();
}

void gearDouble(Canvas c, double s, double t, Color a, Color b) {
  final d = s * 0.38;
  final big = _gear(8, s * 0.26, s * 0.21, s * 0.08);
  final small = _gear(6, s * 0.17, s * 0.13, s * 0.05);
  _drawGear(c, big, Offset(-d * 0.4, -d * 0.3), t * kTau / 8, a, b);
  _drawGear(c, small, Offset(d * 0.4, d * 0.3), -t * kTau / 6 + kTau / 12, b, a);
}

void clockTick(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.40;
  final rect = Rect.fromCircle(center: Offset.zero, radius: R);
  c.drawCircle(
    Offset.zero,
    R,
    Paint()
      ..shader = RadialGradient(colors: [op(b, 0.22), op(a, 0.06)])
          .createShader(rect),
  );
  c.drawCircle(Offset.zero, R, strokeP(a, s * 0.045));
  final minAng = -pi / 2 + t * kTau * 2;
  final hourAng = -pi / 2 + t * kTau;
  for (int i = 0; i < 12; i++) {
    final ang = -pi / 2 + i * kTau / 12;
    final diff = (minAng - ang) % kTau;
    final al = 0.25 + 0.75 * max(0.0, 1 - diff / (kTau / 3));
    c.drawLine(pol(R * 0.80, ang), pol(R * 0.92, ang),
        strokeP(op(a, al), s * 0.025));
  }
  c.drawLine(Offset.zero, pol(R * 0.52, hourAng), strokeP(b, s * 0.045));
  c.drawLine(Offset.zero, pol(R * 0.76, minAng), strokeP(a, s * 0.032));
  glowDot(c, Offset.zero, s * 0.035, a, glow: 0.5);
}

void atomOrbit(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.42;
  final ry = R * 0.36;
  for (int i = 0; i < 3; i++) {
    c.save();
    c.rotate(i * pi / 3);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 2 * R, height: 2 * ry),
        strokeP(op(b, 0.35), s * 0.018));
    final th = t * kTau * (i.isEven ? 1 : -1) + i * 2.1;
    glowDot(c, Offset(R * cos(th), ry * sin(th)), s * 0.04, mix(a, b, i / 2),
        glow: 0.8);
    c.restore();
  }
  glowDot(c, Offset.zero, s * 0.06, a, glow: 1.2);
}

void radar(Canvas c, double s, double t, Color a, Color b) =>
    radarWithDots(c, s, t, a, b, 3);

/// Radar with a custom number of blips ([dots], 1 to 24).
void radarWithDots(
    Canvas c, double s, double t, Color a, Color b, int dots) {
  final rad = s * 0.42;
  final rect = Rect.fromCircle(center: Offset.zero, radius: rad);
  c.drawCircle(Offset.zero, rad, strokeP(op(a, 0.55), s * 0.025));
  c.drawCircle(Offset.zero, rad * 0.66, strokeP(op(a, 0.22), s * 0.015));
  c.drawCircle(Offset.zero, rad * 0.33, strokeP(op(a, 0.22), s * 0.015));
  c.drawLine(Offset(-rad, 0), Offset(rad, 0), strokeP(op(a, 0.15), s * 0.012));
  c.drawLine(Offset(0, -rad), Offset(0, rad), strokeP(op(a, 0.15), s * 0.012));

  c.drawCircle(
    Offset.zero,
    rad,
    Paint()
      ..shader = SweepGradient(
        colors: [op(a, 0.0), op(a, 0.6), op(a, 0.0), op(a, 0.0)],
        stops: const [0.0, 0.35, 0.351, 1.0],
        transform: GradientRotation(-pi / 2 + t * kTau - 0.35 * kTau),
      ).createShader(rect),
  );
  c.drawLine(Offset.zero, pol(rad, -pi / 2 + t * kTau), strokeP(b, s * 0.03));

  const base = [
    [0.55, 0.15],
    [0.30, 0.55],
    [0.70, 0.80],
  ];
  final n = dots.clamp(1, 24);
  for (int i = 0; i < n; i++) {
    final double r;
    final double f;
    if (i < base.length) {
      r = base[i][0];
      f = base[i][1];
    } else {
      f = (i * 0.618034 + 0.07) % 1.0;
      r = 0.2 + 0.65 * ((i * 0.754877 + 0.31) % 1.0);
    }
    final al = 1 - ph(t, -f);
    glowDot(c, pol(rad * r, -pi / 2 + f * kTau), s * 0.03,
        op(b, 0.15 + 0.85 * al),
        glow: 0.7 * al);
  }
}

void ballBounce(Canvas c, double s, double t, Color a, Color b) {
  final r0 = s * 0.10;
  final floor = s * 0.30;
  final h = 4 * t * (1 - t);
  final sq = h < 0.12 ? (0.12 - h) / 0.12 * 0.25 : 0.0;
  final y = floor - h * s * 0.52 - r0 + r0 * sq;
  c.drawOval(
    Rect.fromCenter(
        center: Offset(0, floor + r0 * 0.2),
        width: r0 * 2.2 * (1 - 0.5 * h),
        height: r0 * 0.5),
    fillP(op(a, 0.22 * (1 - 0.6 * h))),
  );
  final rect = Rect.fromCenter(
      center: Offset(0, y), width: r0 * 2 * (1 + sq), height: r0 * 2 * (1 - sq));
  c.drawOval(
    rect.inflate(r0 * 0.15),
    Paint()
      ..color = op(a, 0.3)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r0 * 0.5),
  );
  c.drawOval(
    rect,
    Paint()
      ..isAntiAlias = true
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        colors: [b, a],
      ).createShader(rect),
  );
}

void pacman(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.20;
  final cx = -s * 0.18;
  final m = 0.05 + 0.5 * tri((t * 2) % 1.0);
  final rect = Rect.fromCircle(center: Offset(cx, 0), radius: R);
  c.drawArc(
    rect,
    m,
    kTau - 2 * m,
    true,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [b, a],
      ).createShader(rect),
  );
  c.drawCircle(Offset(cx + R * 0.1, -R * 0.45), R * 0.1,
      fillP(Colors.black.withValues(alpha: 0.7)));
  for (int k = 0; k < 3; k++) {
    final pos = (k - t) % 3.0;
    final x = s * 0.14 + pos * s * 0.105;
    final fadeIn = pos > 2.6 ? (3 - pos) / 0.4 : 1.0;
    final fadeOut = pos < 0.35 ? pos / 0.35 : 1.0;
    c.drawCircle(Offset(x, 0), s * 0.04, fillP(op(b, min(fadeIn, fadeOut))));
  }
}

void petals(Canvas c, double s, double t, Color a, Color b) {
  const n = 8;
  final w = s * 0.26;
  final h = s * 0.12;
  for (int i = 0; i < n; i++) {
    final lead = ph(t, -i / n);
    final f = 1 - lead;
    final k = 0.7 + 0.3 * f;
    c.save();
    c.rotate(i * kTau / n);
    final rect = Rect.fromCenter(center: Offset(s * 0.26, 0), width: w * k, height: h * k);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(h * k / 2)),
      fillP(op(mix(a, b, lead), 0.2 + 0.8 * f)),
    );
    c.restore();
  }
}
