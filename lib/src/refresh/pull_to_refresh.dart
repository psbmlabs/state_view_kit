import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';

import '../loader/app_loader.dart';
import '../loader/loader_source.dart';
import '../loader/orb/orb_loader.dart';
import '../state_view_config.dart';

/// Where the pull gesture is.
enum PullPhase {
  /// Nothing happening.
  idle,

  /// The user is pulling, not far enough yet.
  pulling,

  /// Pulled far enough: letting go now starts the refresh.
  armed,

  /// `onRefresh` is running.
  refreshing,

  /// `onRefresh` finished; the indicator is about to leave.
  done,
}

/// What your own indicator widget gets.
class PullRefreshInfo {
  final PullPhase phase;

  /// 0 to 1 while pulling (1 = armed). Stays 1 while refreshing.
  final double progress;

  /// How many pixels of the indicator area are visible right now.
  final double shown;

  /// The full height of the indicator area.
  final double extent;

  const PullRefreshInfo({
    required this.phase,
    required this.progress,
    required this.shown,
    required this.extent,
  });

  bool get isRefreshing => phase == PullPhase.refreshing;
  bool get isArmed => phase == PullPhase.armed;
  bool get isDone => phase == PullPhase.done;
}

typedef PullIndicatorBuilder = Widget Function(
    BuildContext context, PullRefreshInfo info);

/// Start a refresh from your own code (a button, a push message ...).
///
/// ```dart
/// final controller = PullRefreshController();
/// PullToRefresh(controller: controller, ...);
/// controller.refresh();
/// ```
class PullRefreshController extends ChangeNotifier {
  _PullToRefreshState? _state;
  PullPhase _phase = PullPhase.idle;

  PullPhase get phase => _phase;
  bool get isRefreshing => _phase == PullPhase.refreshing;

  /// Shows the indicator and runs `onRefresh`, as if the user had pulled.
  Future<void> refresh() async => _state?._startRefresh();

  // notifyListeners() is protected, so it is called from inside this class.
  void _setPhaseInternal(PullPhase p) {
    _phase = p;
    notifyListeners();
  }
}

/// All the pull-to-refresh options in one object, so you can reuse them
/// (for example inside `StateViewOptions(pullToRefresh: ...)`).
class PullRefreshConfig {
  /// Any loader of the package: orbs, the 109 spinners, Lottie, SVG, image,
  /// or a widget. Default: `StateViewConfig.defaultLoader`.
  final LoaderSource? loader;
  final double? loaderSize;

  /// Your own indicator. Overrides [loader].
  final PullIndicatorBuilder? indicatorBuilder;

  /// How far (px) the user must pull to arm the refresh. Default 90.
  final double triggerDistance;

  /// Height of the indicator area. Default 64.
  final double extent;

  /// Push the content down while the indicator is shown (header style),
  /// instead of floating over it.
  final bool pushContent;

  /// A round card behind the built-in indicator (not used for orbs).
  final bool indicatorBackground;

  /// A small vibration when the pull becomes "armed".
  final bool haptics;

  /// false (default): scroll views below use clamping physics so the gesture is
  /// identical on Android and iOS. true: keep each platform's own physics.
  final bool keepPlatformPhysics;

  /// How long the indicator stays after `onRefresh` finishes.
  final Duration completeDelay;

  final PullRefreshController? controller;
  final ValueChanged<PullPhase>? onPhaseChanged;

  /// Called when `onRefresh` throws.
  final void Function(Object error, StackTrace stack)? onError;

  const PullRefreshConfig({
    this.loader,
    this.loaderSize,
    this.indicatorBuilder,
    this.triggerDistance = 90,
    this.extent = 64,
    this.pushContent = false,
    this.indicatorBackground = true,
    this.haptics = true,
    this.keepPlatformPhysics = false,
    this.completeDelay = const Duration(milliseconds: 300),
    this.controller,
    this.onPhaseChanged,
    this.onError,
  });

  PullToRefresh build({
    required Widget child,
    required Future<void> Function() onRefresh,
  }) =>
      PullToRefresh(
        onRefresh: onRefresh,
        loader: loader,
        loaderSize: loaderSize,
        indicatorBuilder: indicatorBuilder,
        triggerDistance: triggerDistance,
        extent: extent,
        pushContent: pushContent,
        indicatorBackground: indicatorBackground,
        haptics: haptics,
        keepPlatformPhysics: keepPlatformPhysics,
        completeDelay: completeDelay,
        controller: controller,
        onPhaseChanged: onPhaseChanged,
        onError: onError,
        child: child,
      );
}

/// Pull-to-refresh with YOUR loader: any loader of the package, or a widget
/// you design yourself.
///
/// ```dart
/// PullToRefresh(
///   onRefresh: () => repo.reload(),
///   loader: LoaderSource.spinner(SpinnerType.ringComet),   // package loader
///   child: ListView(...),
/// )
///
/// PullToRefresh(
///   onRefresh: () => repo.reload(),
///   indicatorBuilder: (context, info) => MyIndicator(info),  // your widget
///   child: ListView(...),
/// )
/// ```
///
/// [child] must be a vertical scroll view (ListView, GridView,
/// CustomScrollView, SingleChildScrollView ...). Short lists can be pulled too.
class PullToRefresh extends StatefulWidget {
  final Widget child;

  /// Do your work here (reload with Provider / BLoC / Riverpod / anything).
  /// The indicator stays until the returned future completes.
  final Future<void> Function() onRefresh;

  final LoaderSource? loader;
  final double? loaderSize;
  final PullIndicatorBuilder? indicatorBuilder;
  final double triggerDistance;
  final double extent;
  final bool pushContent;
  final bool indicatorBackground;
  final bool haptics;
  final bool keepPlatformPhysics;
  final Duration completeDelay;
  final bool enabled;
  final PullRefreshController? controller;
  final ValueChanged<PullPhase>? onPhaseChanged;
  final void Function(Object error, StackTrace stack)? onError;

  const PullToRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
    this.loader,
    this.loaderSize,
    this.indicatorBuilder,
    this.triggerDistance = 90,
    this.extent = 64,
    this.pushContent = false,
    this.indicatorBackground = true,
    this.haptics = true,
    this.keepPlatformPhysics = false,
    this.completeDelay = const Duration(milliseconds: 300),
    this.enabled = true,
    this.controller,
    this.onPhaseChanged,
    this.onError,
  });

  @override
  State<PullToRefresh> createState() => _PullToRefreshState();
}

class _PullToRefreshState extends State<PullToRefresh>
    with SingleTickerProviderStateMixin {
  late final ValueNotifier<PullRefreshInfo> _info;
  late final AnimationController _anim;
  Animation<double>? _tween;

  PullPhase _phase = PullPhase.idle;
  double _pull = 0;
  double _shown = 0;
  bool _canPull = false;

  @override
  void initState() {
    super.initState();
    _info = ValueNotifier(_makeInfo());
    _anim = AnimationController(vsync: this)
      ..addListener(() {
        final t = _tween;
        if (t != null) {
          _shown = t.value;
          _publish();
        }
      });
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(covariant PullToRefresh old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?._state = null;
      widget.controller?._state = this;
    }
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    _anim.dispose();
    _info.dispose();
    super.dispose();
  }

  // ── State ─────────────────────────────────────────────────────────────────

  double get _progress {
    if (_phase == PullPhase.refreshing || _phase == PullPhase.done) return 1;
    return (_pull / widget.triggerDistance).clamp(0.0, 1.5);
  }

  PullRefreshInfo _makeInfo() => PullRefreshInfo(
        phase: _phase,
        progress: _progress,
        shown: _shown,
        extent: widget.extent,
      );

  void _publish() => _info.value = _makeInfo();

  void _setPhase(PullPhase p) {
    if (_phase == p) return;
    _phase = p;
    widget.controller?._setPhaseInternal(p);
    widget.onPhaseChanged?.call(p);
  }

  void _animateShown(double to, {int ms = 220, VoidCallback? then}) {
    final from = _shown;
    _anim.stop();
    _anim.duration = Duration(milliseconds: ms);
    _tween = Tween<double>(begin: from, end: to)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward(from: 0).whenComplete(() {
      if (mounted) then?.call();
    });
  }

  void _setPull(double v) {
    _pull = v < 0 ? 0 : v;
    final armed = _pull >= widget.triggerDistance;
    final next = _pull <= 0
        ? PullPhase.idle
        : (armed ? PullPhase.armed : PullPhase.pulling);
    if (next == PullPhase.armed && _phase != PullPhase.armed && widget.haptics) {
      HapticFeedback.mediumImpact();
    }
    _anim.stop();
    _shown = widget.extent * (_progress > 1.25 ? 1.25 : _progress);
    _setPhase(next);
    _publish();
  }

  // ── Scroll handling ───────────────────────────────────────────────────────

  bool _onScroll(ScrollNotification n) {
    if (!widget.enabled || n.depth != 0) return false;
    if (n.metrics.axis != Axis.vertical) return false;
    if (_phase == PullPhase.refreshing || _phase == PullPhase.done) return false;

    if (n is ScrollStartNotification) {
      _canPull = n.dragDetails != null && n.metrics.extentBefore == 0;
    } else if (n is OverscrollNotification) {
      // Clamping physics: pulling down at the top.
      if (_canPull && n.dragDetails != null && n.overscroll < 0) {
        _setPull(_pull - n.overscroll);
      }
    } else if (n is ScrollUpdateNotification) {
      final m = n.metrics;
      if (_canPull && m.pixels < m.minScrollExtent && n.dragDetails != null) {
        // Bouncing physics: the content itself is pulled below the top.
        _setPull(m.minScrollExtent - m.pixels);
      } else if (_pull > 0 && n.dragDetails != null && (n.scrollDelta ?? 0) > 0) {
        // The finger went back up.
        _setPull(_pull - (n.scrollDelta ?? 0));
      }
    } else if ((n is UserScrollNotification &&
            n.direction == ScrollDirection.idle) ||
        n is ScrollEndNotification) {
      _release();
    }
    return false;
  }

  void _release() {
    final had = _canPull || _pull > 0;
    _canPull = false;
    if (!had) return;
    if (_phase == PullPhase.armed) {
      _startRefresh();
    } else if (_pull > 0) {
      _pull = 0;
      _setPhase(PullPhase.idle);
      _animateShown(0, then: _publish);
    }
  }

  Future<void> _startRefresh() async {
    if (_phase == PullPhase.refreshing || _phase == PullPhase.done) return;
    _pull = widget.triggerDistance;
    _setPhase(PullPhase.refreshing);
    _animateShown(widget.extent);
    _publish();

    try {
      await widget.onRefresh();
    } catch (e, st) {
      final cb = widget.onError;
      if (cb != null) {
        cb(e, st);
      } else {
        FlutterError.reportError(FlutterErrorDetails(
          exception: e,
          stack: st,
          library: 'state_view_kit',
          context: ErrorDescription('while running onRefresh'),
        ));
      }
    }
    if (!mounted) return;

    _setPhase(PullPhase.done);
    _publish();
    await Future<void>.delayed(widget.completeDelay);
    if (!mounted) return;

    _pull = 0;
    _animateShown(0, then: () {
      _setPhase(PullPhase.idle);
      _publish();
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    Widget scroll = NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.keepPlatformPhysics
          ? widget.child
          : ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics()),
                overscroll: false,
              ),
              child: widget.child,
            ),
    );

    if (widget.pushContent) {
      scroll = ValueListenableBuilder<PullRefreshInfo>(
        valueListenable: _info,
        child: scroll,
        builder: (context, info, child) =>
            Transform.translate(offset: Offset(0, info.shown), child: child),
      );
    }

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(child: scroll),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: widget.extent,
          child: IgnorePointer(
            child: ValueListenableBuilder<PullRefreshInfo>(
              valueListenable: _info,
              builder: (context, info, _) {
                if (info.shown <= 0.5 && info.phase == PullPhase.idle) {
                  return const SizedBox.shrink();
                }
                final opacity = info.phase == PullPhase.refreshing
                    ? 1.0
                    : (info.shown / widget.extent * 1.4).clamp(0.0, 1.0);
                final content = (widget.indicatorBuilder ?? _defaultIndicator)(
                    context, info);
                return Opacity(
                  opacity: opacity,
                  child: Transform.translate(
                    offset: Offset(0, info.shown - widget.extent),
                    child: SizedBox(height: widget.extent, child: content),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _defaultIndicator(BuildContext context, PullRefreshInfo info) {
    final src = widget.loader ?? StateViewConfig.defaultLoader;
    final size = widget.loaderSize ?? 36.0;
    final p = info.progress > 1 ? 1.0 : info.progress;
    final scale = info.isRefreshing || info.isDone ? 1.0 : 0.55 + 0.45 * p;

    Widget visual;
    if (src.isOrb) {
      // The orb fills while you pull, then keeps its waves moving.
      final fill =
          info.isDone ? 1.0 : (info.isRefreshing ? 0.85 : p * 0.85);
      visual = OrbLoader(
        style: src.type == LoaderType.watch ? OrbStyle.clock : OrbStyle.water,
        progress: fill,
        isLoading: true,
        size: size + 8,
        theme: src.theme,
        spinnerColor: src.spinnerColor,
        letterColor: src.letterColor,
        innerColor: src.innerColor,
        secondaryColor: src.secondaryColor,
        letter: src.letter,
        speed: src.speed,
      );
    } else {
      visual = AppLoader(source: src, size: size);
      if (widget.indicatorBackground) {
        visual = Container(
          width: size + 16,
          height: size + 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.16),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: visual,
        );
      }
    }
    return Center(child: Transform.scale(scale: scale, child: visual));
  }
}
