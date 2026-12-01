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
/// SpinnerLoader(type: SpinnerType.radar, dotCount: 6, speed: 1.5)
/// ```
class SpinnerLoader extends StatefulWidget {
  final SpinnerType type;
  final double size;

  /// Main color. Defaults to [StateViewConfig.primaryColor].
  final Color? color;

  /// Second color. Defaults to a lighter shade of [color].
  final Color? secondaryColor;

  /// Exact time of one loop. Overrides [speed].
  final Duration? duration;

  /// Speed multiplier: 1.0 = normal, 2.0 = twice as fast, 0.5 = half speed.
  /// Defaults to [StateViewConfig.loaderSpeed]. Range 0.1 to 10.
  final double? speed;

  /// Number of visible dots. Used by [SpinnerType.radar] (1 to 24, default 3).
  final int? dotCount;

  const SpinnerLoader({
    super.key,
    required this.type,
    this.size = 56,
    this.color,
    this.secondaryColor,
    this.duration,
    this.speed,
    this.dotCount,
  });

  @override
  State<SpinnerLoader> createState() => _SpinnerLoaderState();
}

class _SpinnerLoaderState extends State<SpinnerLoader>
    with SingleTickerProviderStateMixin {
  Duration get _duration {
    if (widget.duration != null) return widget.duration!;
    final sp = (widget.speed ?? StateViewConfig.loaderSpeed).clamp(0.1, 10.0);
    return Duration(
      microseconds: (spinnerDuration(widget.type).inMicroseconds / sp).round(),
    );
  }

  late final AnimationController _c =
      AnimationController(vsync: this, duration: _duration)..repeat();

  @override
  void didUpdateWidget(covariant SpinnerLoader old) {
    super.didUpdateWidget(old);
    if (old.type != widget.type ||
        old.duration != widget.duration ||
        old.speed != widget.speed) {
      _c.duration = _duration;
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
        painter: _SpinnerPainter(_c, widget.type, a, b, widget.dotCount),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  final Animation<double> animation;
  final SpinnerType type;
  final Color a;
  final Color b;
  final int? dotCount;

  _SpinnerPainter(this.animation, this.type, this.a, this.b, this.dotCount)
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final draw = drawFor(type, dotCount: dotCount);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    draw(canvas, min(size.width, size.height), animation.value, a, b);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter old) =>
      old.type != type ||
      old.a != a ||
      old.b != b ||
      old.dotCount != dotCount;
}
