import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

void squareFlip(Canvas c, double s, double t, Color a, Color b) {
  final side = s * 0.42;
  final stage1 = t < 0.5;
  final p = stage1 ? t * 2 : (t - 0.5) * 2;
  final e = Curves.easeInOutCubic.transform(p);
  final cs = cos(pi * e);
  final front = stage1 ? a : b;
  final back = stage1 ? b : a;
  final col = cs >= 0 ? front : back;
  final sc = max(cs.abs(), 0.04);
  final rr = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset.zero, width: side, height: side),
    Radius.circular(side * 0.2),
  );
  c.drawOval(
    Rect.fromCenter(
        center: Offset(0, side * 0.85), width: side * 0.8 * (stage1 ? sc : 1), height: side * 0.12),
    fillP(op(a, 0.18)),
  );
  c.save();
  if (stage1) {
    c.scale(sc, 1.0);
  } else {
    c.scale(1.0, sc);
  }
  c.drawRRect(
    rr,
    Paint()
      ..color = op(col, 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.18),
  );
  c.drawRRect(
    rr,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [lighten(col, 0.12), col],
      ).createShader(rr.outerRect),
  );
  c.restore();
}

void blocksShuffle(Canvas c, double s, double t, Color a, Color b) {
  const slots = [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)];
  final d = s * 0.17;
  final side = s * 0.26;
  final e = Curves.easeInOutCubic.transform(t);
  for (int i = 0; i < 4; i++) {
    final p = Offset.lerp(slots[i], slots[(i + 1) % 4], e)! * d;
    final k = 1 - 0.18 * sin(e * pi);
    final rect = Rect.fromCenter(center: p, width: side * k, height: side * k);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(side * 0.24));
    final col = mix(a, b, i / 3);
    c.drawRRect(
      rr,
      Paint()
        ..color = op(col, 0.3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.15),
    );
    c.drawRRect(rr, fillP(col));
  }
}

void blocksWave(Canvas c, double s, double t, Color a, Color b) {
  final gap = s * 0.27;
  for (int i = 0; i < 3; i++) {
    for (int j = 0; j < 3; j++) {
      final d = i + j;
      final k = tri(ph(t, -d * 0.12));
      final side = s * 0.20 * (0.35 + 0.65 * k);
      c.save();
      c.translate((i - 1) * gap, (j - 1) * gap);
      c.rotate(k * pi / 2);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: side, height: side),
          Radius.circular(side * 0.28),
        ),
        fillP(op(mix(a, b, d / 4), 0.5 + 0.5 * k)),
      );
      c.restore();
    }
  }
}

void squareMorph(Canvas c, double s, double t, Color a, Color b) {
  final side = s * 0.44;
  final k = tri(t);
  c.save();
  c.rotate(t * pi / 2);
  final rect = Rect.fromCenter(center: Offset.zero, width: side, height: side);
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(side / 2 * k));
  c.drawRRect(
    rr,
    Paint()
      ..color = op(a, 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.2),
  );
  c.drawRRect(
    rr,
    Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [b, a],
      ).createShader(rect),
  );
  c.restore();
}

void hexagonTrace(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.36;
  final path = Path();
  for (int k = 0; k < 6; k++) {
    final p = pol(R, -pi / 2 + k * kTau / 6);
    if (k == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  tracePath(c, path, t, a: a, b: b, width: s * 0.07, frac: 0.35);
}

void triangleTrace(Canvas c, double s, double t, Color a, Color b) {
  final R = s * 0.40;
  final path = Path();
  for (int k = 0; k < 3; k++) {
    final p = pol(R, -pi / 2 + k * kTau / 3);
    if (k == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  path.close();
  tracePath(c, path, t, a: a, b: b, width: s * 0.07, frac: 0.33);
}

void infinityTrace(Canvas c, double s, double t, Color a, Color b) {
  final A = s * 0.40;
  final path = Path();
  const steps = 120;
  for (int k = 0; k <= steps; k++) {
    final th = k / steps * kTau;
    final den = 1 + sin(th) * sin(th);
    final x = A * cos(th) / den;
    final y = A * sin(th) * cos(th) / den;
    if (k == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  tracePath(c, path, t, a: a, b: b, width: s * 0.07, frac: 0.28);
}
