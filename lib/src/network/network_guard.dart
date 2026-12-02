import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../loader/app_loader.dart';
import '../state_view_config.dart';
import '../views/state_message_config.dart';
import '../views/state_message_view.dart';
import 'network_monitor.dart';

/// Built-in designs for [NetworkGuard].
enum NetworkGuardStyle {
  /// A centered card that blocks the screen.
  card,

  /// A bar at the top. The app stays usable.
  banner,

  /// A floating pill at the bottom. The app stays usable.
  toast,

  /// A bottom sheet that blocks the screen.
  bottomSheet,
}

/// Where the guard's widget is placed.
enum NetworkGuardPlacement { fullScreen, center, top, bottom }

/// What your builder gets.
class NetworkGuardInfo {
  /// [NetworkStatus.offline], or [NetworkStatus.online] for the short
  /// "back online" moment.
  final NetworkStatus status;

  /// True while a retry check is running.
  final bool isRetrying;

  /// Call it from your own button. Checks the connection right now.
  final Future<void> Function() retry;

  /// Hides the widget until the connection changes again.
  final VoidCallback dismiss;

  /// When the current offline period began.
  final DateTime? offlineSince;

  const NetworkGuardInfo({
    required this.status,
    required this.isRetrying,
    required this.retry,
    required this.dismiss,
    required this.offlineSince,
  });

  bool get isOffline => status == NetworkStatus.offline;
}

typedef NetworkGuardBuilder = Widget Function(
    BuildContext context, NetworkGuardInfo info);

/// Shows something when the internet is gone - anything you design.
///
/// Put it once in `MaterialApp.builder`:
/// ```dart
/// MaterialApp(
///   builder: (context, child) => NetworkGuard(child: child!),
/// )
/// ```
///
/// * Pick a built-in look: `style: NetworkGuardStyle.toast` (card, banner,
///   toast, bottomSheet) and change its texts / icon with `config`.
/// * Or design everything yourself with `offlineBuilder` (overlay, popup,
///   bottom sheet, toast, a full page ... any widget).
class NetworkGuard extends StatefulWidget {
  /// Usually the `child` of `MaterialApp.builder`.
  final Widget child;

  /// Use your own monitor. Default: the shared `NetworkMonitor.instance`.
  final NetworkMonitor? monitor;

  final NetworkGuardStyle style;

  /// Your own widget for the offline state. Overrides the built-in design.
  final NetworkGuardBuilder? offlineBuilder;

  /// Texts, icon, colors, button of the built-in offline design.
  final StateMessageConfig? config;

  /// Show a short message when the connection returns.
  final bool showBackOnline;
  final NetworkGuardBuilder? backOnlineBuilder;
  final StateMessageConfig? backOnlineConfig;
  final Duration backOnlineDuration;

  /// Override the style's default place / blocking behaviour.
  final NetworkGuardPlacement? placement;

  /// true: a barrier covers the app and swallows touches.
  /// false: the app stays usable around your widget.
  final bool? blocking;
  final Color? barrierColor;

  /// Blur behind the barrier (blocking only).
  final double? barrierBlur;

  /// Tapping the barrier hides the widget until the connection changes.
  final bool dismissible;

  /// Keep top / bottom widgets away from the notch and the system bars.
  final bool safeArea;

  final Duration transitionDuration;
  final Curve curve;

  /// Called when the status really changes.
  final ValueChanged<NetworkStatus>? onStatusChanged;

  const NetworkGuard({
    super.key,
    required this.child,
    this.monitor,
    this.style = NetworkGuardStyle.card,
    this.offlineBuilder,
    this.config,
    this.showBackOnline = false,
    this.backOnlineBuilder,
    this.backOnlineConfig,
    this.backOnlineDuration = const Duration(seconds: 2),
    this.placement,
    this.blocking,
    this.barrierColor,
    this.barrierBlur,
    this.dismissible = false,
    this.safeArea = true,
    this.transitionDuration = const Duration(milliseconds: 260),
    this.curve = Curves.easeOutCubic,
    this.onStatusChanged,
  });

  @override
  State<NetworkGuard> createState() => _NetworkGuardState();
}

class _NetworkGuardState extends State<NetworkGuard> {
  late NetworkMonitor _m;
  NetworkStatus _prev = NetworkStatus.unknown;
  bool _retrying = false;
  bool _dismissed = false;
  bool _showBack = false;
  Timer? _backTimer;

  @override
  void initState() {
    super.initState();
    _attach(widget.monitor ?? NetworkMonitor.instance);
  }

  void _attach(NetworkMonitor m) {
    _m = m;
    _m.retain();
    _m.addListener(_onChange);
    _prev = _m.status;
  }

  void _detach() {
    _m.removeListener(_onChange);
    _m.release();
  }

  @override
  void didUpdateWidget(covariant NetworkGuard old) {
    super.didUpdateWidget(old);
    final next = widget.monitor ?? NetworkMonitor.instance;
    if (!identical(next, _m)) {
      _detach();
      _attach(next);
    }
  }

  @override
  void dispose() {
    _backTimer?.cancel();
    _detach();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    final s = _m.status;
    if (s != _prev) {
      final was = _prev;
      _prev = s;
      widget.onStatusChanged?.call(s);
      if (s == NetworkStatus.offline) {
        _dismissed = false;
        _showBack = false;
        _backTimer?.cancel();
      }
      if (s == NetworkStatus.online &&
          was == NetworkStatus.offline &&
          widget.showBackOnline) {
        _showBack = true;
        _backTimer?.cancel();
        _backTimer = Timer(widget.backOnlineDuration, () {
          if (mounted) setState(() => _showBack = false);
        });
      }
    }
    setState(() {});
  }

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await _m.recheck();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  // ── Style defaults ────────────────────────────────────────────────────────

  NetworkGuardPlacement get _placement =>
      widget.placement ??
      switch (widget.style) {
        NetworkGuardStyle.card => NetworkGuardPlacement.center,
        NetworkGuardStyle.banner => NetworkGuardPlacement.top,
        NetworkGuardStyle.toast => NetworkGuardPlacement.bottom,
        NetworkGuardStyle.bottomSheet => NetworkGuardPlacement.bottom,
      };

  bool get _blocking =>
      widget.blocking ??
      switch (widget.style) {
        NetworkGuardStyle.card => true,
        NetworkGuardStyle.banner => false,
        NetworkGuardStyle.toast => false,
        NetworkGuardStyle.bottomSheet => true,
      };

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final offline = _m.status == NetworkStatus.offline && !_dismissed;
    final showing = offline || _showBack;
    final info = NetworkGuardInfo(
      status: offline ? NetworkStatus.offline : NetworkStatus.online,
      isRetrying: _retrying,
      retry: _retry,
      dismiss: () => setState(() => _dismissed = true),
      offlineSince: _m.offlineSince,
    );
    final placement = _placement;
    final blocking = _blocking;
    final backOnline = !offline;

    Widget barrier = const SizedBox.shrink(key: ValueKey('no-barrier'));
    if (showing && blocking) {
      Widget b = ColoredBox(color: widget.barrierColor ?? Colors.black54);
      final blur = widget.barrierBlur;
      if (blur != null && blur > 0) {
        b = BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: b,
        );
      }
      barrier = GestureDetector(
        key: const ValueKey('barrier'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.dismissible ? info.dismiss : null,
        child: b,
      );
    }

    Widget content = const SizedBox.shrink(key: ValueKey('no-content'));
    if (showing) {
      content = KeyedSubtree(
        key: ValueKey(backOnline ? 'back-online' : 'offline'),
        child: _place(context, info, placement, backOnline),
      );
    }

    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: widget.transitionDuration,
            layoutBuilder: _fillLayout,
            child: barrier,
          ),
        ),
        Positioned.fill(
          child: AnimatedSwitcher(
            duration: widget.transitionDuration,
            switchInCurve: widget.curve,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: _fillLayout,
            transitionBuilder: (c, a) => _transition(c, a, placement),
            child: content,
          ),
        ),
      ],
    );
  }

  static Widget _fillLayout(Widget? current, List<Widget> previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      );

  Widget _transition(
      Widget child, Animation<double> a, NetworkGuardPlacement p) {
    switch (p) {
      case NetworkGuardPlacement.top:
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
              .animate(a),
          child: child,
        );
      case NetworkGuardPlacement.bottom:
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
              .animate(a),
          child: child,
        );
      case NetworkGuardPlacement.center:
        return FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(a),
            child: child,
          ),
        );
      case NetworkGuardPlacement.fullScreen:
        return FadeTransition(opacity: a, child: child);
    }
  }

  Widget _place(BuildContext context, NetworkGuardInfo info,
      NetworkGuardPlacement placement, bool backOnline) {
    final custom = backOnline ? widget.backOnlineBuilder : widget.offlineBuilder;
    final bool builtIn = custom == null;
    Widget content =
        custom == null ? _builtIn(context, info, backOnline) : custom(context, info);

    // The built-in banner / sheet paint under the system bars themselves.
    final selfSafe = builtIn &&
        (widget.style == NetworkGuardStyle.banner ||
            widget.style == NetworkGuardStyle.bottomSheet);

    content = Material(type: MaterialType.transparency, child: content);

    if (widget.safeArea && !selfSafe) {
      content = SafeArea(
        top: placement == NetworkGuardPlacement.top,
        bottom: placement == NetworkGuardPlacement.bottom,
        left: placement == NetworkGuardPlacement.top ||
            placement == NetworkGuardPlacement.bottom,
        right: placement == NetworkGuardPlacement.top ||
            placement == NetworkGuardPlacement.bottom,
        child: content,
      );
    }

    switch (placement) {
      case NetworkGuardPlacement.fullScreen:
        return SizedBox.expand(child: content);
      case NetworkGuardPlacement.center:
        return Center(child: content);
      case NetworkGuardPlacement.top:
        return Align(alignment: Alignment.topCenter, child: content);
      case NetworkGuardPlacement.bottom:
        return Align(alignment: Alignment.bottomCenter, child: content);
    }
  }

  // ── Built-in designs ──────────────────────────────────────────────────────

  StateMessageConfig _cfg(bool backOnline) {
    const none = StateMessageConfig();
    if (backOnline) {
      return (widget.backOnlineConfig ?? none).merge(const StateMessageConfig(
        visual: StateVisual.icon(Icons.wifi_rounded),
        color: Color(0xFF2E9E5B),
        title: 'Back online',
        showAction: false,
      ));
    }
    return (widget.config ?? none).merge(StateMessageConfig(
      visual: const StateVisual.icon(Icons.wifi_off_rounded),
      color: const Color(0xFFE53935),
      title: StateViewConfig.offlineTitle,
      message: StateViewConfig.offlineMessage,
      actionLabel: StateViewConfig.retryLabel,
      actionIcon: Icons.refresh_rounded,
    ));
  }

  Widget _builtIn(BuildContext context, NetworkGuardInfo info, bool backOnline) {
    final cfg = _cfg(backOnline);
    switch (widget.style) {
      case NetworkGuardStyle.banner:
        return _bar(context, info, cfg, backOnline, toast: false);
      case NetworkGuardStyle.toast:
        return _bar(context, info, cfg, backOnline, toast: true);
      case NetworkGuardStyle.card:
        return _card(context, info, cfg, backOnline);
      case NetworkGuardStyle.bottomSheet:
        return _sheet(context, info, cfg, backOnline);
    }
  }

  Widget _retryButton(NetworkGuardInfo info, StateMessageConfig cfg) {
    final accent = cfg.color ?? const Color(0xFFE53935);
    final label = Text(cfg.actionLabel ?? 'Retry');
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        minimumSize: const Size(0, 38),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      onPressed: info.isRetrying ? null : info.retry,
      child: info.isRetrying
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (cfg.actionIcon != null) ...[
                  Icon(cfg.actionIcon, size: 16),
                  const SizedBox(width: 6),
                ],
                label,
              ],
            ),
    );
  }

  StateMessageConfig _withAction(
      NetworkGuardInfo info, StateMessageConfig cfg, bool backOnline) {
    final wantsButton =
        !backOnline && (cfg.showAction ?? true) && cfg.actionLabel != null;
    return cfg.merge(StateMessageConfig(
      action: wantsButton ? _retryButton(info, cfg) : null,
      padding: EdgeInsets.zero,
    ));
  }

  List<BoxShadow> get _shadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  Widget _card(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool backOnline) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _shadow,
      ),
      child: StateMessageView.config(_withAction(info, cfg, backOnline),
          inline: true),
    );
  }

  Widget _sheet(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool backOnline) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: _shadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurface.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              StateMessageView.config(_withAction(info, cfg, backOnline),
                  inline: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool backOnline,
      {required bool toast}) {
    final accent = cfg.color ?? const Color(0xFFE53935);
    final bg = toast ? const Color(0xFF1F2937) : accent;
    final fg = toast ? accent : Colors.white;

    Widget? lead;
    final v = cfg.visual;
    if ((cfg.showVisual ?? true) && v != null) {
      if (v.icon != null) {
        lead = Icon(v.icon, size: 20, color: v.color ?? (toast ? accent : Colors.white));
      } else if (v.source != null) {
        lead = AppLoader(source: v.source, size: 24);
      } else {
        lead = v.child;
      }
    }

    final title = (cfg.showTitle ?? true) ? cfg.title : null;
    final msg = (cfg.showMessage ?? false) ? cfg.message : null;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null && title.isNotEmpty)
          Text(title,
              style: cfg.titleStyle ??
                  const TextStyle(
                      color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        if (msg != null && msg.isNotEmpty)
          Text(msg,
              style: cfg.messageStyle ??
                  const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );

    Widget? action;
    if (!backOnline && (cfg.showAction ?? true)) {
      action = cfg.action;
      if (action == null && cfg.actionLabel != null) {
        action = TextButton(
          style: TextButton.styleFrom(
            foregroundColor: fg,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10),
          ),
          onPressed: info.isRetrying ? null : info.retry,
          child: info.isRetrying
              ? SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                )
              : Text(cfg.actionLabel!),
        );
      }
    }

    final row = Row(
      mainAxisSize: toast ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (lead != null) ...[lead, const SizedBox(width: 10)],
        Flexible(child: texts),
        if (action != null) ...[const SizedBox(width: 8), action],
      ],
    );

    if (toast) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(28),
          boxShadow: _shadow,
        ),
        child: row,
      );
    }
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(bottom: false, child: row),
    );
  }
}

/// Rebuilds with the current internet status - for placing "no internet"
/// UI anywhere inside a screen.
///
/// ```dart
/// NetworkStatusBuilder(
///   builder: (context, status) =>
///       status == NetworkStatus.offline ? const MyOfflineStrip() : const SizedBox(),
/// )
/// ```
class NetworkStatusBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, NetworkStatus status) builder;
  final NetworkMonitor? monitor;

  const NetworkStatusBuilder({super.key, required this.builder, this.monitor});

  @override
  State<NetworkStatusBuilder> createState() => _NetworkStatusBuilderState();
}

class _NetworkStatusBuilderState extends State<NetworkStatusBuilder> {
  late NetworkMonitor _m;

  @override
  void initState() {
    super.initState();
    _m = widget.monitor ?? NetworkMonitor.instance;
    _m.retain();
    _m.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _m.removeListener(_changed);
    _m.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _m.status);
}
