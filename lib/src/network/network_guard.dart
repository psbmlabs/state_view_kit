import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../loader/app_loader.dart';
import '../state_view_config.dart';
import '../views/state_message_config.dart';
import '../views/state_message_view.dart';
import 'network_monitor.dart';

/// Built-in premium designs for [NetworkGuard].
enum NetworkGuardStyle {
  /// A centered card with a pulsing icon. Blocks the screen.
  card,

  /// A frosted-glass card over a blurred screen. Blocks the screen.
  glass,

  /// A whole page with a big pulsing icon. Blocks the screen.
  fullPage,

  /// A colored bar at the top. The app stays usable.
  banner,

  /// A small "Offline" pill at the top with a pulsing dot. The app stays usable.
  pill,

  /// A floating card at the bottom. The app stays usable.
  toast,

  /// A bar attached to the bottom edge with a progress line. The app stays usable.
  snackbar,

  /// A bottom sheet. Blocks the screen.
  bottomSheet,
}

/// Where the guard's widget is placed.
enum NetworkGuardPlacement { fullScreen, center, top, bottom }

/// What your widget / builder gets.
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

  /// Use it INSIDE the widget you gave to [NetworkGuard]:
  /// `NetworkGuardInfo.of(context).retry` (retry, isRetrying, dismiss ...).
  static NetworkGuardInfo of(BuildContext context) {
    final info = maybeOf(context);
    assert(info != null,
        'NetworkGuardInfo.of() must be used inside a widget shown by NetworkGuard.');
    return info!;
  }

  static NetworkGuardInfo? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NetworkGuardScope>()?.info;
}

/// Gives the widget shown by [NetworkGuard] access to [NetworkGuardInfo].
class NetworkGuardScope extends InheritedWidget {
  final NetworkGuardInfo info;

  const NetworkGuardScope({super.key, required this.info, required super.child});

  @override
  bool updateShouldNotify(NetworkGuardScope old) =>
      old.info.status != info.status ||
      old.info.isRetrying != info.isRetrying ||
      old.info.offlineSince != info.offlineSince;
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
/// * Pick one of 8 built-in looks with `style` and change its texts / icon /
///   colors with `config`.
/// * Or design ONE widget yourself and hand it over with `offline:`
///   (or `NetworkGuard.popup / .fullScreen / .banner / .toast / .bottomSheet`).
/// * "Back online": show nothing (default), a built-in message, or a different
///   design of your own (`backOnline`, `backOnlineStyle`, ...).
class NetworkGuard extends StatefulWidget {
  /// Usually the `child` of `MaterialApp.builder`.
  final Widget child;

  /// Use your own monitor. Default: the shared `NetworkMonitor.instance`.
  final NetworkMonitor? monitor;

  /// The built-in design (ignored when you give [offline] / [offlineBuilder]).
  final NetworkGuardStyle style;

  // ── Offline ───────────────────────────────────────────────────────────────

  /// THE SIMPLE WAY: design one widget and give it here. It is shown when the
  /// internet is gone. Inside it, `NetworkGuardInfo.of(context)` gives you
  /// `retry`, `isRetrying` and `dismiss`.
  final Widget? offline;

  /// Same as [offline] but with the info passed in.
  final NetworkGuardBuilder? offlineBuilder;

  /// Texts, icon, colors, button of the built-in offline design.
  final StateMessageConfig? config;

  /// Override the style's default place / blocking behaviour.
  final NetworkGuardPlacement? placement;

  /// true: a barrier covers the app and swallows touches.
  /// false: the app stays usable around your widget.
  final bool? blocking;

  // ── Back online ───────────────────────────────────────────────────────────

  /// Show something when the connection returns? Default: only if you gave
  /// [backOnline], [backOnlineBuilder] or [backOnlineConfig]. Set `false` to
  /// show nothing at all, `true` for the built-in "Back online" message.
  final bool? showBackOnline;

  /// A different widget for the moment the connection returns.
  final Widget? backOnline;
  final NetworkGuardBuilder? backOnlineBuilder;

  /// Texts / icon / colors of the built-in "Back online" design.
  final StateMessageConfig? backOnlineConfig;

  /// Built-in design of the "Back online" message. Default: the same as
  /// [style], or `toast` when [style] blocks the screen.
  final NetworkGuardStyle? backOnlineStyle;
  final NetworkGuardPlacement? backOnlinePlacement;
  final bool? backOnlineBlocking;

  /// How long the "Back online" message stays (default 2 s).
  final Duration backOnlineDuration;

  // ── Barrier & motion ──────────────────────────────────────────────────────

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
    this.offline,
    this.offlineBuilder,
    this.config,
    this.placement,
    this.blocking,
    this.showBackOnline,
    this.backOnline,
    this.backOnlineBuilder,
    this.backOnlineConfig,
    this.backOnlineStyle,
    this.backOnlinePlacement,
    this.backOnlineBlocking,
    this.backOnlineDuration = const Duration(seconds: 2),
    this.barrierColor,
    this.barrierBlur,
    this.dismissible = false,
    this.safeArea = true,
    this.transitionDuration = const Duration(milliseconds: 280),
    this.curve = Curves.easeOutCubic,
    this.onStatusChanged,
  });

  /// Your widget as a centered popup. Blocks the app behind it.
  const NetworkGuard.popup({
    Key? key,
    required Widget child,
    required Widget offline,
    Widget? backOnline,
    bool? showBackOnline,
    Color? barrierColor,
    double? barrierBlur,
    bool dismissible = false,
    NetworkMonitor? monitor,
    ValueChanged<NetworkStatus>? onStatusChanged,
  }) : this(
          key: key,
          child: child,
          offline: offline,
          backOnline: backOnline,
          showBackOnline: showBackOnline,
          style: NetworkGuardStyle.card,
          barrierColor: barrierColor,
          barrierBlur: barrierBlur,
          dismissible: dismissible,
          monitor: monitor,
          onStatusChanged: onStatusChanged,
        );

  /// Your widget as a full page. Blocks the app.
  const NetworkGuard.fullScreen({
    Key? key,
    required Widget child,
    required Widget offline,
    Widget? backOnline,
    bool? showBackOnline,
    NetworkMonitor? monitor,
    ValueChanged<NetworkStatus>? onStatusChanged,
  }) : this(
          key: key,
          child: child,
          offline: offline,
          backOnline: backOnline,
          showBackOnline: showBackOnline,
          style: NetworkGuardStyle.fullPage,
          monitor: monitor,
          onStatusChanged: onStatusChanged,
        );

  /// Your widget as a bar at the top. The app stays usable.
  const NetworkGuard.banner({
    Key? key,
    required Widget child,
    required Widget offline,
    Widget? backOnline,
    bool? showBackOnline,
    bool safeArea = true,
    NetworkMonitor? monitor,
    ValueChanged<NetworkStatus>? onStatusChanged,
  }) : this(
          key: key,
          child: child,
          offline: offline,
          backOnline: backOnline,
          showBackOnline: showBackOnline,
          style: NetworkGuardStyle.banner,
          safeArea: safeArea,
          monitor: monitor,
          onStatusChanged: onStatusChanged,
        );

  /// Your widget floating at the bottom (a toast). The app stays usable.
  const NetworkGuard.toast({
    Key? key,
    required Widget child,
    required Widget offline,
    Widget? backOnline,
    bool? showBackOnline,
    bool safeArea = true,
    NetworkMonitor? monitor,
    ValueChanged<NetworkStatus>? onStatusChanged,
  }) : this(
          key: key,
          child: child,
          offline: offline,
          backOnline: backOnline,
          showBackOnline: showBackOnline,
          style: NetworkGuardStyle.toast,
          safeArea: safeArea,
          monitor: monitor,
          onStatusChanged: onStatusChanged,
        );

  /// Your widget as a bottom sheet. Blocks the app behind it.
  const NetworkGuard.bottomSheet({
    Key? key,
    required Widget child,
    required Widget offline,
    Widget? backOnline,
    bool? showBackOnline,
    Color? barrierColor,
    double? barrierBlur,
    bool dismissible = false,
    bool safeArea = true,
    NetworkMonitor? monitor,
    ValueChanged<NetworkStatus>? onStatusChanged,
  }) : this(
          key: key,
          child: child,
          offline: offline,
          backOnline: backOnline,
          showBackOnline: showBackOnline,
          style: NetworkGuardStyle.bottomSheet,
          barrierColor: barrierColor,
          barrierBlur: barrierBlur,
          dismissible: dismissible,
          safeArea: safeArea,
          monitor: monitor,
          onStatusChanged: onStatusChanged,
        );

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

  bool get _wantsBackOnline =>
      widget.showBackOnline ??
      (widget.backOnline != null ||
          widget.backOnlineBuilder != null ||
          widget.backOnlineConfig != null);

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
          _wantsBackOnline) {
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

  static NetworkGuardPlacement _placementOf(NetworkGuardStyle s) => switch (s) {
        NetworkGuardStyle.card => NetworkGuardPlacement.center,
        NetworkGuardStyle.glass => NetworkGuardPlacement.center,
        NetworkGuardStyle.fullPage => NetworkGuardPlacement.fullScreen,
        NetworkGuardStyle.banner => NetworkGuardPlacement.top,
        NetworkGuardStyle.pill => NetworkGuardPlacement.top,
        NetworkGuardStyle.toast => NetworkGuardPlacement.bottom,
        NetworkGuardStyle.snackbar => NetworkGuardPlacement.bottom,
        NetworkGuardStyle.bottomSheet => NetworkGuardPlacement.bottom,
      };

  static bool _blockingOf(NetworkGuardStyle s) => switch (s) {
        NetworkGuardStyle.card ||
        NetworkGuardStyle.glass ||
        NetworkGuardStyle.fullPage ||
        NetworkGuardStyle.bottomSheet =>
          true,
        _ => false,
      };

  NetworkGuardStyle get _backStyle =>
      widget.backOnlineStyle ??
      (_blockingOf(widget.style) ? NetworkGuardStyle.toast : widget.style);

  NetworkGuardStyle _styleFor(bool back) => back ? _backStyle : widget.style;

  NetworkGuardPlacement _placement(bool back) => back
      ? (widget.backOnlinePlacement ?? _placementOf(_backStyle))
      : (widget.placement ?? _placementOf(widget.style));

  bool _blocking(bool back) => back
      ? (widget.backOnlineBlocking ?? _blockingOf(_backStyle))
      : (widget.blocking ?? _blockingOf(widget.style));

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final offline = _m.status == NetworkStatus.offline && !_dismissed;
    final showing = offline || _showBack;
    final back = !offline;
    final info = NetworkGuardInfo(
      status: offline ? NetworkStatus.offline : NetworkStatus.online,
      isRetrying: _retrying,
      retry: _retry,
      dismiss: () => setState(() => _dismissed = true),
      offlineSince: _m.offlineSince,
    );

    Widget barrier = const SizedBox.shrink(key: ValueKey('no-barrier'));
    Widget content = const SizedBox.shrink(key: ValueKey('no-content'));

    if (showing) {
      final placement = _placement(back);
      if (_blocking(back)) {
        final glass = _styleFor(back) == NetworkGuardStyle.glass && !back;
        Widget b = ColoredBox(
          color: widget.barrierColor ?? (glass ? Colors.black38 : Colors.black54),
        );
        final blur = widget.barrierBlur ?? (glass ? 8.0 : null);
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
      content = KeyedSubtree(
        key: ValueKey(back ? 'back-online' : 'offline'),
        child: _place(context, info, placement, back),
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
            layoutBuilder: _fillLayout,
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

  /// Slides / scales the widget in. (Leaving is a fade.)
  Widget _entrance(Widget child, NetworkGuardPlacement p) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: widget.transitionDuration,
      curve: widget.curve,
      child: child,
      builder: (context, t, c) {
        switch (p) {
          case NetworkGuardPlacement.top:
            return FractionalTranslation(translation: Offset(0, -(1 - t)), child: c);
          case NetworkGuardPlacement.bottom:
            return FractionalTranslation(translation: Offset(0, 1 - t), child: c);
          case NetworkGuardPlacement.center:
            return Transform.scale(scale: 0.94 + 0.06 * t, child: c);
          case NetworkGuardPlacement.fullScreen:
            return c!;
        }
      },
    );
  }

  Widget _place(BuildContext context, NetworkGuardInfo info,
      NetworkGuardPlacement placement, bool back) {
    final NetworkGuardBuilder? custom = back
        ? (widget.backOnlineBuilder ??
            (widget.backOnline == null ? null : (_, __) => widget.backOnline!))
        : (widget.offlineBuilder ??
            (widget.offline == null ? null : (_, __) => widget.offline!));
    final style = _styleFor(back);

    Widget content =
        custom == null ? _builtIn(context, info, back, style) : custom(context, info);

    // These built-in looks paint under the system bars on their own.
    final selfSafe = custom == null &&
        (style == NetworkGuardStyle.banner ||
            style == NetworkGuardStyle.snackbar ||
            style == NetworkGuardStyle.bottomSheet ||
            style == NetworkGuardStyle.fullPage);

    content = Material(
      type: MaterialType.transparency,
      child: NetworkGuardScope(info: info, child: content),
    );

    final edge = placement == NetworkGuardPlacement.top ||
        placement == NetworkGuardPlacement.bottom;
    if (widget.safeArea && !selfSafe) {
      content = SafeArea(
        top: placement == NetworkGuardPlacement.top,
        bottom: placement == NetworkGuardPlacement.bottom,
        left: edge,
        right: edge,
        child: content,
      );
    }

    content = _entrance(content, placement);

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

  static const _red = Color(0xFFE53935);
  static const _green = Color(0xFF2E9E5B);
  static const _dark = Color(0xFF1F2937);

  StateMessageConfig _cfg(bool back, NetworkGuardStyle style) {
    const none = StateMessageConfig();
    if (back) {
      return (widget.backOnlineConfig ?? none).merge(const StateMessageConfig(
        visual: StateVisual.icon(Icons.wifi_rounded),
        color: _green,
        title: 'Back online',
        showAction: false,
      ));
    }
    final accent = widget.config?.color ?? _red;
    final big = style == NetworkGuardStyle.card ||
        style == NetworkGuardStyle.glass ||
        style == NetworkGuardStyle.fullPage;
    return (widget.config ?? none).merge(StateMessageConfig(
      visual: big
          ? StateVisual.widget(_PulseIcon(
              icon: Icons.wifi_off_rounded,
              color: accent,
              size: style == NetworkGuardStyle.fullPage ? 46 : 30,
            ))
          : const StateVisual.icon(Icons.wifi_off_rounded),
      color: accent,
      title: StateViewConfig.offlineTitle,
      message: StateViewConfig.offlineMessage,
      actionLabel: StateViewConfig.retryLabel,
      actionIcon: Icons.refresh_rounded,
    ));
  }

  Widget _builtIn(BuildContext context, NetworkGuardInfo info, bool back,
      NetworkGuardStyle style) {
    final cfg = _cfg(back, style);
    switch (style) {
      case NetworkGuardStyle.card:
        return _card(context, info, cfg, back);
      case NetworkGuardStyle.glass:
        return _glass(context, info, cfg, back);
      case NetworkGuardStyle.fullPage:
        return _fullPage(context, info, cfg, back);
      case NetworkGuardStyle.bottomSheet:
        return _sheet(context, info, cfg, back);
      case NetworkGuardStyle.banner:
        return _bar(info, cfg, back, toast: false);
      case NetworkGuardStyle.toast:
        return _bar(info, cfg, back, toast: true);
      case NetworkGuardStyle.pill:
        return _pill(info, cfg, back);
      case NetworkGuardStyle.snackbar:
        return _snack(info, cfg, back);
    }
  }

  List<BoxShadow> get _shadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.18),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ];

  Widget _retryButton(NetworkGuardInfo info, StateMessageConfig cfg,
      {bool glass = false, bool large = false}) {
    final accent = cfg.color ?? _red;
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: glass ? Colors.white : accent,
        foregroundColor: glass ? accent : Colors.white,
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.symmetric(horizontal: large ? 28 : 18, vertical: 8),
        minimumSize: Size(large ? 190 : 0, large ? 46 : 38),
        textStyle: TextStyle(
            fontSize: large ? 15 : 13, fontWeight: FontWeight.w600),
      ),
      onPressed: info.isRetrying ? null : info.retry,
      child: info.isRetrying
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: glass ? accent : Colors.white),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (cfg.actionIcon != null) ...[
                  Icon(cfg.actionIcon, size: large ? 18 : 16),
                  const SizedBox(width: 6),
                ],
                Text(cfg.actionLabel ?? 'Retry'),
              ],
            ),
    );
  }

  StateMessageConfig _withAction(NetworkGuardInfo info, StateMessageConfig cfg,
      bool back, {bool glass = false, bool large = false}) {
    final wants = !back && (cfg.showAction ?? true) && cfg.actionLabel != null;
    return cfg.merge(StateMessageConfig(
      action: wants ? _retryButton(info, cfg, glass: glass, large: large) : null,
      padding: EdgeInsets.zero,
    ));
  }

  Widget _card(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool back) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 28),
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.12)),
        boxShadow: _shadow,
      ),
      child: StateMessageView.config(_withAction(info, cfg, back), inline: true),
    );
  }

  Widget _glass(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool back) {
    final c = cfg.merge(const StateMessageConfig(
      titleStyle: TextStyle(
          color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
      messageStyle: TextStyle(color: Colors.white70, fontSize: 13),
    ));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
              ),
              child: StateMessageView.config(
                  _withAction(info, c, back, glass: true),
                  inline: true),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fullPage(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool back) {
    final c = cfg.merge(const StateMessageConfig(
      compact: false,
      spacing: 18,
      maxWidth: 360,
      titleStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
    ));
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: StateMessageView.config(
                _withAction(info, c, back, large: true),
                inline: true),
          ),
        ),
      ),
    );
  }

  Widget _sheet(BuildContext context, NetworkGuardInfo info,
      StateMessageConfig cfg, bool back) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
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
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurface.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              StateMessageView.config(_withAction(info, cfg, back),
                  inline: true),
            ],
          ),
        ),
      ),
    );
  }

  // Small pieces shared by the compact designs.

  Widget? _lead(StateMessageConfig cfg, Color iconColor, double size) {
    final v = cfg.visual;
    if (!(cfg.showVisual ?? true) || v == null) return null;
    if (v.icon != null) return Icon(v.icon, size: size, color: v.color ?? iconColor);
    if (v.source != null) return AppLoader(source: v.source, size: size + 4);
    return v.child;
  }

  Widget _texts(StateMessageConfig cfg) {
    final title = (cfg.showTitle ?? true) ? cfg.title : null;
    final msg = (cfg.showMessage ?? false) ? cfg.message : null;
    return Column(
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
  }

  Widget? _textAction(NetworkGuardInfo info, StateMessageConfig cfg, bool back,
      Color fg) {
    if (back || !(cfg.showAction ?? true)) return null;
    if (cfg.action != null) return cfg.action;
    if (cfg.actionLabel == null) return null;
    return TextButton(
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

  Widget _row(bool toastLike, Widget? lead, Widget texts, Widget? action) => Row(
        mainAxisSize: toastLike ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (lead != null) ...[lead, const SizedBox(width: 10)],
          Flexible(child: texts),
          if (action != null) ...[const SizedBox(width: 8), action],
        ],
      );

  Widget _bar(NetworkGuardInfo info, StateMessageConfig cfg, bool back,
      {required bool toast}) {
    final accent = cfg.color ?? _red;
    final row = _row(
      toast,
      _lead(cfg, toast ? accent : Colors.white, 20),
      _texts(cfg),
      _textAction(info, cfg, back, toast ? accent : Colors.white),
    );
    if (toast) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _dark,
          borderRadius: BorderRadius.circular(28),
          boxShadow: _shadow,
        ),
        child: row,
      );
    }
    return Container(
      width: double.infinity,
      color: accent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SafeArea(bottom: false, child: row),
    );
  }

  Widget _pill(NetworkGuardInfo info, StateMessageConfig cfg, bool back) {
    final accent = cfg.color ?? _red;
    final title = (cfg.showTitle ?? true) ? (cfg.title ?? '') : '';
    final showAction = !back && (cfg.showAction ?? true);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(14, 7, 10, 7),
      decoration: BoxDecoration(
        color: _dark,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _shadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulseDot(color: accent),
          if (title.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(title,
                style: cfg.titleStyle ??
                    const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
          ],
          if (showAction) ...[
            const SizedBox(width: 6),
            cfg.action ??
                InkResponse(
                  onTap: info.isRetrying ? null : info.retry,
                  radius: 16,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: info.isRetrying
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.refresh_rounded,
                            size: 16, color: Colors.white70),
                  ),
                ),
          ] else
            const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _snack(NetworkGuardInfo info, StateMessageConfig cfg, bool back) {
    final accent = cfg.color ?? _red;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _dark,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: _shadow,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 2,
              child: info.isRetrying
                  ? LinearProgressIndicator(
                      minHeight: 2,
                      color: accent,
                      backgroundColor: Colors.transparent,
                    )
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: _row(
                false,
                _lead(cfg, accent, 20),
                _texts(cfg),
                _textAction(info, cfg, back, accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Little animated parts (they exist only while the offline UI is visible) ──

class _PulseIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;
  const _PulseIcon({required this.icon, required this.color, required this.size});

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.size * 2.6;
    return RepaintBoundary(
      child: SizedBox(
        width: box,
        height: box,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(box),
              painter: _RingsPainter(_c, widget.color, widget.size),
            ),
            Container(
              width: widget.size * 1.9,
              height: widget.size * 1.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: 0.12),
              ),
              child: Icon(widget.icon, size: widget.size, color: widget.color),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  final Animation<double> t;
  final Color color;
  final double iconSize;

  _RingsPainter(this.t, this.color, this.iconSize) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final inner = iconSize * 0.95;
    final outer = size.width / 2;
    for (int i = 0; i < 2; i++) {
      final p = (t.value + i * 0.5) % 1.0;
      canvas.drawCircle(
        c,
        inner + (outer - inner) * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color.withValues(alpha: 0.34 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter old) =>
      old.color != color || old.iconSize != iconSize;
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.35, end: 1).animate(_c),
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.6),
              blurRadius: 6 * math.sqrt2,
            ),
          ],
        ),
      ),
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
