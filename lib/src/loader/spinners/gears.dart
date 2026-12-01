import 'dart:math';
import 'package:flutter/material.dart';
import 'spinner_utils.dart';

Path _poly(int teeth, double ro, double ri,
    {double t0 = 0.12, double t1 = 0.38, double t2 = 0.5}) {
  final p = Path();
  final step = kTau / teeth;
  for (int k = 0; k < teeth; k++) {
    final a0 = k * step;
    final pts = [
      pol(ri, a0),
      pol(ro, a0 + t0 * step),
      pol(ro, a0 + t1 * step),
      pol(ri, a0 + t2 * step),
    ];
    for (int j = 0; j < pts.length; j++) {
      if (k == 0 && j == 0) {
        p.moveTo(pts[j].dx, pts[j].dy);
      } else {
        p.lineTo(pts[j].dx, pts[j].dy);
      }
    }
  }
  return p..close();
}

Path _star(int n, double ro, double ri) {
  final p = Path();
  for (int k = 0; k < n * 2; k++) {
    final r = k.isEven ? ro : ri;
    final pt = pol(r, k * pi / n);
    if (k == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  return p..close();
}

Paint _fill(double radius, Color a, Color b) => Paint()
  ..isAntiAlias = true
  ..shader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [b, a],
  ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));

Paint _joined(Color col, double w) => Paint()
  ..color = col
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round
  ..isAntiAlias = true;

void _gear(Canvas c, double s, double t, Color a, Color b, int style) {
  final fine = style <= 4;
  final teeth = style == 4 ? 20 : (fine ? 24 : 8);
  final ro = s * 0.42;
  final ri = s * (fine ? 0.37 : 0.33);
  final w = s * 0.03;
  c.save();
  c.rotate(t * kTau);
  switch (style) {
    case 0: // fine, ring
      c.drawPath(_poly(teeth, ro, ri), _joined(a, w));
      c.drawCircle(Offset.zero, ri * 0.72, strokeP(b, w));
      break;
    case 1: // fine, hub
      c.drawPath(_poly(teeth, ro, ri), _joined(a, w));
      c.drawCircle(Offset.zero, ri * 0.5, strokeP(b, w));
      c.drawCircle(Offset.zero, s * 0.05, fillP(a));
      break;
    case 2: // fine, spokes
      c.drawPath(_poly(teeth, ro, ri), _joined(a, w));
      c.drawCircle(Offset.zero, ri * 0.6, strokeP(b, w));
      for (int k = 0; k < 3; k++) {
        c.drawLine(Offset.zero, pol(ri * 0.6, k * kTau / 3), strokeP(b, w));
      }
      break;
    case 3: // fine, target
      c.drawPath(_poly(teeth, ro, ri), _joined(a, w));
      c.drawCircle(Offset.zero, ri * 0.78, strokeP(op(b, 0.9), w));
      c.drawCircle(Offset.zero, ri * 0.56, strokeP(op(b, 0.7), w));
      c.drawCircle(Offset.zero, ri * 0.34, strokeP(op(b, 0.5), w));
      break;
    case 4: // fine, mesh of holes
      c.drawPath(_poly(teeth, ro, ri), _joined(a, w));
      for (int k = 0; k < 8; k++) {
        c.drawCircle(pol(ri * 0.62, k * kTau / 8), s * 0.028, fillP(b));
      }
      c.drawCircle(Offset.zero, ri * 0.2, strokeP(a, w));
      break;
    case 5: // bold, hole
      final p5 = _poly(teeth, ro, ri)..fillType = PathFillType.evenOdd;
      p5.addOval(Rect.fromCircle(center: Offset.zero, radius: s * 0.12));
      c.drawPath(p5, _fill(ro, a, b));
      break;
    case 6: // bold, hole + dot
      final p6 = _poly(teeth, ro, ri)..fillType = PathFillType.evenOdd;
      p6.addOval(Rect.fromCircle(center: Offset.zero, radius: s * 0.15));
      c.drawPath(p6, _fill(ro, a, b));
      c.drawCircle(Offset.zero, s * 0.055, fillP(b));
      break;
    case 7: // bold, hole + ring
      final p7 = _poly(teeth, ro, ri)..fillType = PathFillType.evenOdd;
      p7.addOval(Rect.fromCircle(center: Offset.zero, radius: s * 0.17));
      c.drawPath(p7, _fill(ro, a, b));
      c.drawCircle(Offset.zero, s * 0.09, strokeP(b, s * 0.03));
      break;
    case 8: // bold, solid
      final p8 = _poly(teeth, ro, ri, t0: 0.08, t1: 0.42);
      c.drawPath(p8, _fill(ro, a, b));
      c.drawPath(p8, _joined(a, s * 0.03));
      break;
    case 9: // star burst
      final p9 = _star(8, ro, s * 0.14)..fillType = PathFillType.evenOdd;
      p9.addOval(Rect.fromCircle(center: Offset.zero, radius: s * 0.04));
      c.drawPath(p9, _fill(ro, a, b));
      c.drawPath(p9, _joined(a, s * 0.02));
      break;
    case 10: // outline
      c.drawPath(_poly(teeth, ro, ri), _joined(a, s * 0.045));
      c.drawCircle(Offset.zero, s * 0.1, strokeP(a, s * 0.045));
      break;
    default: // 11: outline + hub
      c.drawPath(_poly(teeth, ro, ri), _joined(a, s * 0.045));
      c.drawCircle(Offset.zero, s * 0.14, strokeP(a, s * 0.04));
      c.drawCircle(Offset.zero, s * 0.05, fillP(b));
  }
  c.restore();
}

void gearFineRing(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 0);
void gearFineHub(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 1);
void gearFineSpokes(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 2);
void gearFineTarget(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 3);
void gearFineMesh(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 4);
void gearBoldHole(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 5);
void gearBoldDot(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 6);
void gearBoldRing(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 7);
void gearBoldSolid(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 8);
void gearStar(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 9);
void gearOutline(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 10);
void gearOutlineHub(Canvas c, double s, double t, Color a, Color b) => _gear(c, s, t, a, b, 11);
