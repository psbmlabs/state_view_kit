import 'dart:math';
import 'package:flutter/material.dart';
import 'liquid_loading_theme.dart';
import 'liquid_circular_painter.dart';

/// Internal phase tracker for the optimistic progress animation.
///
/// ```
/// idle ──▶ sprint (0→65%, 500ms)
///              │
///              ▼
///          crawl (65→92%, ~10s, asymptotic)
///              │
///       [set(false) called]
///              │
///              ▼
///        completing (current→100%, 300ms)
///              │
///              ▼
///           done (hold at 100%, 150ms) ──▶ idle
/// ```
enum _LoadingPhase { idle, sprint, crawl, completing, done }

/// The standalone, reusable Custom Liquid Loading Indicator widget.
///
/// Can be placed directly anywhere in the widget tree (inline, center, card, etc.).
///
/// Supports direct entity color parameters matching [CustomRefreshIndicator]:
/// - [spinnerColor]: primary liquid and spinning arc color.
/// - [letterColor]: color of the centered letter once covered by liquid.
/// - [innerColor]: background color inside the circular orb.
class CustomLoadingIndicator extends StatefulWidget {
  /// Explicit fill progress (0.0 to 1.0).
  /// If null and [isLoading] is true, it automatically animates with
  /// optimistic sprint → crawl → complete phases.
  final double? progress;

  /// Whether the loading indicator is active.
  final bool isLoading;

  /// Signals the completion phase — animates from current progress to 100%.
  /// Used internally by [CustomLoadingOverlay]. Callers controlling
  /// [isLoading] directly do not need to set this; the indicator will
  /// auto-complete when [isLoading] transitions from true to false.
  final bool isCompleting;

  /// Called when the completion animation finishes (progress reaches 100%).
  final VoidCallback? onCompleted;

  /// Optional diameter of the loading orb. Overrides [CustomLoadingTheme.size] if provided.
  final double? size;

  /// Primary color for the spinning arc and liquid fill (matches CustomRefreshIndicator).
  final Color? spinnerColor;

  /// Color for the centered letter (matches CustomRefreshIndicator).
  final Color? letterColor;

  /// Background color inside the circular orb (matches CustomRefreshIndicator).
  final Color? innerColor;

  /// Alias for [spinnerColor].
  final Color? primaryColor;

  /// Optional secondary liquid wave gradient color.
  final Color? secondaryColor;

  /// Centered text, maximum 2 characters (e.g. "P", "PB").
  final String? letter;

  /// Visual theme configuration. If provided, direct color parameters override individual theme fields.
  final CustomLoadingTheme? theme;

  /// Optional message shown below the loading orb (e.g. "Loading...").
  final String? message;

  /// Custom text style for [message].
  final TextStyle? messageStyle;

  const CustomLoadingIndicator({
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
  });

  /// Factory constructor for the neon purple/cyan theme.
  factory CustomLoadingIndicator.neon({
    Key? key,
    double? progress,
    bool isLoading = true,
    double? size,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    String? message,
    TextStyle? messageStyle,
  }) {
    return CustomLoadingIndicator(
      key: key,
      progress: progress,
      isLoading: isLoading,
      size: size,
      spinnerColor: spinnerColor,
      letterColor: letterColor,
      innerColor: innerColor,
      theme: CustomLoadingTheme.neon(size: size),
      message: message,
      messageStyle: messageStyle,
    );
  }

  /// Factory constructor for the brand magenta/gold theme.
  factory CustomLoadingIndicator.brand({
    Key? key,
    double? progress,
    bool isLoading = true,
    double? size,
    Color? spinnerColor,
    Color? letterColor,
    Color? innerColor,
    String? message,
    TextStyle? messageStyle,
  }) {
    return CustomLoadingIndicator(
      key: key,
      progress: progress,
      isLoading: isLoading,
      size: size,
      spinnerColor: spinnerColor,
      letterColor: letterColor,
      innerColor: innerColor,
      theme: CustomLoadingTheme.brand(size: size),
      message: message,
      messageStyle: messageStyle,
    );
  }

  @override
  State<CustomLoadingIndicator> createState() => _CustomLoadingIndicatorState();
}

class _CustomLoadingIndicatorState extends State<CustomLoadingIndicator>
    with TickerProviderStateMixin {
  /// Continuous loop controller for painter effects (shimmer, edge animation).
  late final AnimationController _effectController;

  /// Phase-based controller that drives sprint, crawl, and completion progress.
  late AnimationController _progressController;

  _LoadingPhase _phase = _LoadingPhase.idle;

  /// The progress value at the moment completion was triggered.
  double _completionStartProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _effectController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _progressController = AnimationController(vsync: this);

    if (widget.isLoading && widget.progress == null) {
      _startSprint();
    }
    if (widget.isLoading) {
      _effectController.repeat();
    }
  }

  // ── Phase transitions ─────────────────────────────────────────────────────

  /// Phase 1: Sprint 0 → 65% in 500ms (easeOut).
  void _startSprint() {
    _phase = _LoadingPhase.sprint;
    _progressController.duration = const Duration(milliseconds: 700);
    _progressController.forward(from: 0.0).then((_) {
      if (mounted && _phase == _LoadingPhase.sprint) {
        _startCrawl();
      }
    });
    if (!_effectController.isAnimating) {
      _effectController.repeat();
    }
  }

  /// Phase 2: Crawl 65 → 92% over ~10s (decelerate — barely moves).
  void _startCrawl() {
    _phase = _LoadingPhase.crawl;
    _progressController.duration = const Duration(milliseconds: 15000);
    _progressController.forward(from: 0.0);
    // No .then() — crawl runs until interrupted by completion.
  }

  /// Phase 3: Complete from current → 100% in 300ms (easeOut).
  void _startCompletion() {
    if (_phase == _LoadingPhase.completing || _phase == _LoadingPhase.done) return;
    _completionStartProgress = _currentAutoProgress;
    _phase = _LoadingPhase.completing;
    _progressController.stop();
    _progressController.duration = const Duration(milliseconds: 350);
    _progressController.forward(from: 0.0).then((_) {
      if (mounted && _phase == _LoadingPhase.completing) {
        setState(() => _phase = _LoadingPhase.done);
        widget.onCompleted?.call();
        // Hold at 100% so the user clearly sees the full circle.
        Future.delayed(const Duration(milliseconds: 350), () {
          if (mounted && _phase == _LoadingPhase.done && !widget.isLoading) {
            setState(() => _phase = _LoadingPhase.idle);
            _effectController.stop();
          }
        });
      }
    });
  }

  /// Computes the current auto-progress based on the active phase.
  double get _currentAutoProgress {
    switch (_phase) {
      case _LoadingPhase.idle:
        return 0.0;
      case _LoadingPhase.sprint:
        // 0 → 0.65
        return 0.70 * Curves.easeOutCubic.transform(_progressController.value);
      case _LoadingPhase.crawl:
        // 0.65 → 0.92 (asymptotically)
        // linear, slow and steady
        return 0.70 + 0.23 * _progressController.value;
      case _LoadingPhase.completing:
        // _completionStartProgress → 1.0
        return _completionStartProgress +
            (1.0 - _completionStartProgress) * Curves.easeInOut.transform(_progressController.value);
      case _LoadingPhase.done:
        return 1.0;
    }
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void didUpdateWidget(covariant CustomLoadingIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Explicit isCompleting signal from overlay.
    if (widget.isCompleting && !oldWidget.isCompleting) {
      _startCompletion();
      return;
    }

    // isLoading turned ON.
    if (widget.isLoading && !oldWidget.isLoading) {
      if (widget.progress == null) {
        _startSprint();
      }
      if (!_effectController.isAnimating) {
        _effectController.repeat();
      }
      return;
    }

    // isLoading turned OFF (inline usage — no explicit isCompleting signal).
    if (!widget.isLoading && oldWidget.isLoading && !widget.isCompleting) {
      if (widget.progress == null &&
          _phase != _LoadingPhase.idle &&
          _phase != _LoadingPhase.done) {
        _startCompletion();
      } else if (widget.progress != null) {
        _effectController.stop();
      }
    }
  }

  @override
  void dispose() {
    _effectController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Determine visibility: show while loading, completing, or in an active phase.
    final shouldShow = widget.isLoading ||
        widget.isCompleting ||
        _phase == _LoadingPhase.sprint ||
        _phase == _LoadingPhase.crawl ||
        _phase == _LoadingPhase.completing ||
        _phase == _LoadingPhase.done ||
        (widget.progress != null && widget.progress! > 0.0);

    if (!shouldShow) {
      return const SizedBox.shrink();
    }

    final effectiveTheme = CustomLoadingTheme.resolve(
      baseTheme: widget.theme,
      spinnerColor: widget.spinnerColor,
      letterColor: widget.letterColor,
      innerColor: widget.innerColor,
      primaryColor: widget.primaryColor,
      secondaryColor: widget.secondaryColor,
      letter: widget.letter,
      size: widget.size,
    );
    final effectiveSize = effectiveTheme.size;

    return AnimatedBuilder(
      animation: Listenable.merge([_effectController, _progressController]),
      builder: (context, _) {
        final double currentProgress;
        double pulseScale = 1.0;

        if (widget.progress != null) {
          // Explicit progress mode — display as-is.
          currentProgress = widget.progress!.clamp(0.0, 1.0);
        } else {
          // Auto-progress mode — phase-based optimistic fill.
          currentProgress = _currentAutoProgress;
          if (_phase == _LoadingPhase.done) {
            pulseScale = 1.0 + 0.03 * sin(_effectController.value * pi);
          }
        }

        final indicator = Transform.scale(
          scale: pulseScale,
          child: SizedBox(
            width: effectiveSize,
            height: effectiveSize,
            child: CustomPaint(
              painter: LiquidCircularPainter(
                progress: currentProgress,
                animationValue: _effectController.value,
                theme: effectiveTheme,
              ),
            ),
          ),
        );

        if (widget.message == null || widget.message!.isEmpty) {
          return Center(child: indicator);
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              const SizedBox(height: 12),
              Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: widget.messageStyle ??
                    TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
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

