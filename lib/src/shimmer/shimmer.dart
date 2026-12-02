import 'package:flutter/material.dart';

import '../state_view_config.dart';

/// Direction the shimmer light travels.
enum ShimmerDirection { ltr, rtl, ttb, btt }

/// Turns ANY widget into a shimmer loader. The light sweeps over the shapes
/// of [child] (boxes, text, circles, images, cards ... whatever you build).
///
/// ```dart
/// Shimmer(child: MyCardWidget(dummyData))            // your own design
/// Shimmer(enabled: isLoading, child: MyRealScreen()) // real UI becomes shimmer while loading
/// myWidget.withShimmer(baseColor: Colors.grey.shade300)
/// ```
///
/// Colors default to `StateViewConfig.shimmerBaseColor/HighlightColor`, then
/// to a light/dark theme-aware pair.
class Shimmer extends StatefulWidget {
  final Widget child;

  /// The resting color of the shapes.
  final Color? baseColor;

  /// The color of the moving light.
  final Color? highlightColor;

  /// Time of one sweep. Default 1.4 s (or `StateViewConfig.shimmerPeriod`).
  final Duration? period;

  final ShimmerDirection? direction;

  /// When false the child is shown as is (state of the child is kept).
  final bool enabled;

  const Shimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.period,
    this.direction,
    this.enabled = true,
  });

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  final GlobalKey _childKey = GlobalKey();

  Duration get _period =>
      widget.period ??
      StateViewConfig.shimmerPeriod ??
      const Duration(milliseconds: 1400);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: _period);
    if (widget.enabled) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant Shimmer old) {
    super.didUpdateWidget(old);
    if (old.period != widget.period) {
      _c.duration = _period;
      if (_c.isAnimating) _c.repeat();
    }
    if (old.enabled != widget.enabled) {
      if (widget.enabled) {
        _c.repeat();
      } else {
        _c.stop();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _childKey, child: widget.child);
    if (!widget.enabled) return child;

    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = widget.baseColor ??
        StateViewConfig.shimmerBaseColor ??
        (dark ? const Color(0xFF2B2B2B) : const Color(0xFFE3E3E3));
    final highlight = widget.highlightColor ??
        StateViewConfig.shimmerHighlightColor ??
        (dark ? const Color(0xFF3F3F3F) : const Color(0xFFF6F6F6));
    final dir = widget.direction ??
        StateViewConfig.shimmerDirection ??
        ShimmerDirection.ltr;
    final vertical = dir == ShimmerDirection.ttb || dir == ShimmerDirection.btt;
    final reverse = dir == ShimmerDirection.rtl || dir == ShimmerDirection.btt;

    return AnimatedBuilder(
      animation: _c,
      child: child,
      builder: (context, child) {
        final p = reverse ? 1.0 - 2.0 * _c.value : -1.0 + 2.0 * _c.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: [base, highlight, base],
            stops: const [0.35, 0.5, 0.65],
            begin: vertical ? Alignment.topCenter : Alignment.centerLeft,
            end: vertical ? Alignment.bottomCenter : Alignment.centerRight,
            transform: _SlideTransform(p, vertical),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

class _SlideTransform extends GradientTransform {
  final double percent;
  final bool vertical;
  const _SlideTransform(this.percent, this.vertical);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return vertical
        ? Matrix4.translationValues(0.0, bounds.height * percent, 0.0)
        : Matrix4.translationValues(bounds.width * percent, 0.0, 0.0);
  }
}

/// `anyWidget.withShimmer()` - same as wrapping it in a [Shimmer].
extension ShimmerWidgetX on Widget {
  Widget withShimmer({
    Color? baseColor,
    Color? highlightColor,
    Duration? period,
    ShimmerDirection? direction,
    bool enabled = true,
  }) =>
      Shimmer(
        baseColor: baseColor,
        highlightColor: highlightColor,
        period: period,
        direction: direction,
        enabled: enabled,
        child: this,
      );
}
