import 'package:flutter/material.dart';

/// Lightweight shimmer effect (no external dependency).
///
/// Wrap any widget built from [ShimmerBox]es (or any opaque shapes):
/// ```dart
/// Shimmer(child: ShimmerBox(width: 120, height: 16))
/// ```
class Shimmer extends StatefulWidget {
  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final Duration period;

  const Shimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.period = const Duration(milliseconds: 1400),
  });

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.period)..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = widget.baseColor ??
        (dark ? const Color(0xFF2B2B2B) : const Color(0xFFE3E3E3));
    final highlight = widget.highlightColor ??
        (dark ? const Color(0xFF3F3F3F) : const Color(0xFFF6F6F6));

    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: [base, highlight, base],
            stops: const [0.35, 0.5, 0.65],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            transform: _SlideTransform(-1.0 + 2.0 * _c.value),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

class _SlideTransform extends GradientTransform {
  final double percent;
  const _SlideTransform(this.percent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * percent, 0.0, 0.0);
  }
}
