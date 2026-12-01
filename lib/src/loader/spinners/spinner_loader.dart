import 'dart:math';
import 'package:flutter/material.dart';

import '../../state_view_config.dart';
import 'spinner_registry.dart';
import 'spinner_type.dart';
import 'spinner_utils.dart';

/// One of the 109 built-in animated spinners.
///
/// ```dart
/// SpinnerLoader(type: SpinnerType.ringComet, color: Colors.orange)
/// ```
class SpinnerLoader extends StatefulWidget {
  final SpinnerType type;
  final double size;

  /// Main color. Defaults to [StateViewConfig.primaryColor].
  final Color? color;

  /// Second color. Defaults to a lighter shade of [color].
  final Color? secondaryColor;

  /// One loop. Defaults to a sensible duration per spinner.
  final Duration? duration;

  const SpinnerLoader({
    super.key,
    required this.type,
    this.size = 56,
    this.color,
    this.secondaryColor,
    this.duration,
  });

  @override
  State<SpinnerLoader> createState() => _SpinnerLoaderState();
}

class _SpinnerLoaderState extends State<SpinnerLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration ?? spinnerDuration(widget.type),
  )..repeat();

  @override
  void didUpdateWidget(covariant SpinnerLoader old) {
    super.didUpdateWidget(old);
    if (old.type != widget.type || old.duration != widget.duration) {
      _c.duration = widget.duration ?? spinnerDuration(widget.type);
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.color ?? StateViewConfig.primaryColor;
    final b = widget.secondaryColor ?? lighten(a);
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _SpinnerPainter(_c, widget.type, a, b),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  final Animation<double> animation;
  final SpinnerType type;
  final Color a;
  final Color b;

  _SpinnerPainter(this.animation, this.type, this.a, this.b)
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final draw = kSpinnerDraws[type];
    if (draw == null) return;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    draw(canvas, min(size.width, size.height), animation.value, a, b);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter old) =>
      old.type != type || old.a != a || old.b != b;
}
