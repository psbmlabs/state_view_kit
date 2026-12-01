import 'dart:math';
import 'package:flutter/material.dart';
import '../../state_view_config.dart';
import 'clock_orb_painter.dart';
import 'orb_theme.dart';
import 'water_orb_painter.dart';

/// Which orb animation to draw.
enum OrbStyle {
  /// Water rising inside a glass orb.
  water,

  /// Clockwise "watch" fill.
  clock,
}

/// Internal phase of the automatic progress animation.
///
/// idle -> sprint (0 -> 70 %, 0.7 s) -> crawl (70 -> 93 %, 15 s, linear)
///      -> completing (current -> 100 %, 0.35 s) -> done (hold) -> idle
enum _Phase { idle, sprint, crawl, completing, done }

/// The orb loader widget (water or clock fill).
///
/// Progress is automatic (fast start, slow linear crawl, smooth finish when
/// [isLoading] turns false) unless you pass an explicit [progress].
class OrbLoader extends StatefulWidget {
  /// Explicit fill (0.0 to 1.0). When null the automatic progress is used.
  final double? progress;

  final bool isLoading;

  /// Animate to 100 % (used by the overlay).
  final bool isCompleting;

  final VoidCallback? onCompleted;

  final double? size;
  final Color? spinnerColor;
  final Color? letterColor;
  final Color? innerColor;
  final Color? primaryColor;
  final Color? secondaryColor;

  /// Center text, maximum 2 characters.
  final String? letter;

  final OrbTheme? theme;
  final String? message;
  final TextStyle? messageStyle;
  final OrbStyle style;

  /// Speed of the waves / shimmer: 1.0 = normal, 2.0 = twice as fast.
  /// Defaults to [StateViewConfig.loaderSpeed]. (The fill progress timing is
  /// not affected.)
  final double? speed;

  const OrbLoader({
    super.key,
    this.progress,
    this.isLoading = true,
    this.isCompleting = false,
    this.onCompleted,
    this.size,
    this.spinnerColor,
    this.letterColor,
    this.innerColor,
    this.primaryColor,
    this.secondaryColor,
    this.letter,
    this.theme,
    this.message,
    this.messageStyle,
    this.style = OrbStyle.water,
    this.speed,
  });

  @override
  State<OrbLoader> createState() => _OrbLoaderState();
}

class _OrbLoaderState extends State<OrbLoader> with TickerProviderStateMixin {
  late final AnimationController _effect;
  late final AnimationController _progress;

  _Phase _phase = _Phase.idle;
  double _completionStart = 0.0;

  Duration get _effectDuration {
    final sp = (widget.speed ?? StateViewConfig.loaderSpeed).clamp(0.1, 10.0);
    return Duration(microseconds: (2200000 / sp).round());
  }

  @override
  void initState() {
    super.initState();
    _effect = AnimationController(
      vsync: this,
      duration: _effectDuration,
    );
    _progress = AnimationController(vsync: this);

    if (widget.isLoading && widget.progress == null) _startSprint();
    if (widget.isLoading) _effect.repeat();
  }

  void _startSprint() {
    _phase = _Phase.sprint;
    _progress.duration = const Duration(milliseconds: 700);
    _progress.forward(from: 0.0).then((_) {
      if (mounted && _phase == _Phase.sprint) _startCrawl();
    });
    if (!_effect.isAnimating) _effect.repeat();
  }

  void _startCrawl() {
    _phase = _Phase.crawl;
    _progress.duration = const Duration(milliseconds: 15000);
    _progress.forward(from: 0.0);
  }

  void _startCompletion() {
    if (_phase == _Phase.completing || _phase == _Phase.done) return;
    _completionStart = _autoProgress;
    _phase = _Phase.completing;
    _progress.stop();
    _progress.duration = const Duration(milliseconds: 350);
    _progress.forward(from: 0.0).then((_) {
      if (mounted && _phase == _Phase.completing) {
        setState(() => _phase = _Phase.done);
        widget.onCompleted?.call();
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted && _phase == _Phase.done && !widget.isLoading) {
            setState(() => _phase = _Phase.idle);
            _effect.stop();
          }
        });
      }
    });
  }

  double get _autoProgress {
    switch (_phase) {
      case _Phase.idle:
        return 0.0;
      case _Phase.sprint:
        return 0.70 * Curves.easeOutCubic.transform(_progress.value);
      case _Phase.crawl:
        return 0.70 + 0.23 * _progress.value; // linear, slow and steady
      case _Phase.completing:
        return _completionStart +
            (1.0 - _completionStart) *
                Curves.easeInOut.transform(_progress.value);
      case _Phase.done:
        return 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant OrbLoader old) {
    super.didUpdateWidget(old);

    if (old.speed != widget.speed) {
      final running = _effect.isAnimating;
      _effect.duration = _effectDuration;
      if (running) _effect.repeat();
    }

    if (widget.isCompleting && !old.isCompleting) {
      _startCompletion();
      return;
    }

    if (widget.isLoading && !old.isLoading) {
      if (widget.progress == null) _startSprint();
      if (!_effect.isAnimating) _effect.repeat();
      return;
    }

    if (!widget.isLoading && old.isLoading && !widget.isCompleting) {
      if (widget.progress == null &&
          _phase != _Phase.idle &&
          _phase != _Phase.done) {
        _startCompletion();
      } else if (widget.progress != null) {
        _effect.stop();
      }
    }
  }

  @override
  void dispose() {
    _effect.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.isLoading ||
        widget.isCompleting ||
        _phase != _Phase.idle ||
        (widget.progress != null && widget.progress! > 0.0);
    if (!show) return const SizedBox.shrink();

    final theme = OrbTheme.resolve(
      baseTheme: widget.theme,
      spinnerColor: widget.spinnerColor,
      letterColor: widget.letterColor,
      innerColor: widget.innerColor,
      primaryColor: widget.primaryColor,
      secondaryColor: widget.secondaryColor,
      letter: widget.letter,
      size: widget.size,
    );

    return AnimatedBuilder(
      animation: Listenable.merge([_effect, _progress]),
      builder: (context, _) {
        final double value;
        double pulse = 1.0;
        if (widget.progress != null) {
          value = widget.progress!.clamp(0.0, 1.0);
        } else {
          value = _autoProgress;
          if (_phase == _Phase.done) {
            pulse = 1.0 + 0.03 * sin(_effect.value * pi);
          }
        }

        final CustomPainter painter = widget.style == OrbStyle.clock
            ? ClockOrbPainter(
                progress: value,
                animationValue: _effect.value,
                theme: theme,
              )
            : WaterOrbPainter(
                progress: value,
                animationValue: _effect.value,
                theme: theme,
              );

        final orb = Transform.scale(
          scale: pulse,
          child: SizedBox(
            width: theme.size,
            height: theme.size,
            child: CustomPaint(painter: painter),
          ),
        );

        if (widget.message == null || widget.message!.isEmpty) {
          return Center(child: orb);
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              orb,
              const SizedBox(height: 12),
              Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: widget.messageStyle ??
                    TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.8),
                      letterSpacing: 0.4,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
