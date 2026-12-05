import 'dart:async';

import 'package:flutter/material.dart';

import 'loader/app_loader.dart';
import 'loader/loader_source.dart';
import 'network/network_monitor.dart';
import 'refresh/pull_to_refresh.dart';
import 'shimmer/shimmer.dart';
import 'shimmer/skeletons.dart';
import 'state_view_config.dart';
import 'view_status.dart';
import 'views/state_message_config.dart';
import 'views/state_message_view.dart';

typedef StateDataBuilder<T> = Widget Function(BuildContext context, T data);
typedef StateErrorBuilder = Widget Function(
    BuildContext context, Object? error, VoidCallback retry);
typedef StateRetryBuilder = Widget Function(
    BuildContext context, VoidCallback retry);

/// Look & behaviour of a [StateView]. Create one and reuse it on many screens.
///
/// Each state can be customised with a [StateMessageConfig] (picture, title,
/// text, button - each one optional). What you do not set falls back to the
/// global styles in `StateViewConfig`, then to the built-in defaults.
class StateViewOptions {
  /// Detect offline automatically (via connectivity_plus).
  final bool checkConnectivity;

  /// Retry automatically when the connection comes back after an error.
  final bool autoRetryOnReconnect;

  // ── Loading ───────────────────────────────────────────────────────────────

  final LoadingStyle? loadingStyle;

  /// Custom loader used when [loadingStyle] is [LoadingStyle.loader].
  final LoaderSource? loader;

  /// Size of the loader (default 80).
  final double? loaderSize;

  /// Text under the loader. Null = no text.
  final String? loadingMessage;
  final TextStyle? loadingMessageStyle;

  /// Your own skeleton for [LoadingStyle.shimmer]. ANY widget works - boxes,
  /// text, circles, cards, your real layout with dummy data. StateView wraps
  /// it in a [Shimmer] for you, so it becomes a shimmer loader.
  final Widget? skeleton;

  /// Same as [skeleton] but built with a `BuildContext` (theme, media query).
  final WidgetBuilder? skeletonBuilder;

  /// Shimmer colors / speed / direction for this screen. Null = the global
  /// `StateViewConfig` values, then theme-aware defaults.
  final Color? shimmerBaseColor;
  final Color? shimmerHighlightColor;
  final Duration? shimmerPeriod;
  final ShimmerDirection? shimmerDirection;

  // ── Message states ────────────────────────────────────────────────────────

  final StateMessageConfig? empty;
  final StateMessageConfig? error;
  final StateMessageConfig? offline;
  final StateMessageConfig? success;

  /// What the success state shows (see [SuccessDisplay]).
  final SuccessDisplay successDisplay;

  /// For [SuccessDisplay.messageThenContent]: how long the message stays.
  final Duration successMessageDuration;

  /// Pull to refresh. Give a [PullRefreshConfig] to turn it on (with any
  /// loader of the package or your own indicator). Needs `onRefresh` in manual
  /// (`.status`) mode; `.future` and `.stream` reload by themselves.
  final PullRefreshConfig? pullToRefresh;

  // ── Full overrides (replace the whole state with your own widget) ─────────

  final WidgetBuilder? loadingBuilder;
  final WidgetBuilder? emptyBuilder;
  final StateErrorBuilder? errorBuilder;
  final StateRetryBuilder? offlineBuilder;

  // ── Simple text/icon shortcuts (the config objects above are more complete)

  final String? emptyTitle;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final String? emptyActionLabel;
  final String? errorTitle;
  final String? errorMessage;
  final String? offlineTitle;
  final String? offlineMessage;
  final String? retryLabel;

  final Duration transitionDuration;
  final AnimatedSwitcherTransitionBuilder? transitionBuilder;

  const StateViewOptions({
    this.checkConnectivity = true,
    this.autoRetryOnReconnect = true,
    this.loadingStyle,
    this.loader,
    this.loaderSize,
    this.loadingMessage,
    this.loadingMessageStyle,
    this.skeleton,
    this.skeletonBuilder,
    this.shimmerBaseColor,
    this.shimmerHighlightColor,
    this.shimmerPeriod,
    this.shimmerDirection,
    this.empty,
    this.error,
    this.offline,
    this.success,
    this.successDisplay = SuccessDisplay.content,
    this.successMessageDuration = const Duration(milliseconds: 1500),
    this.pullToRefresh,
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.offlineBuilder,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon,
    this.emptyActionLabel,
    this.errorTitle,
    this.errorMessage,
    this.offlineTitle,
    this.offlineMessage,
    this.retryLabel,
    this.transitionDuration = const Duration(milliseconds: 350),
    this.transitionBuilder,
  });
}

/// One widget that manages a whole screen's UI state:
/// loading skeleton, empty, error, offline, success, retry and animated
/// transitions.
///
/// ```dart
/// StateView<List<Product>>.future(
///   future: () => repo.fetchProducts(),
///   builder: (context, products) => ProductList(products),
/// )
/// ```
class StateView<T> extends StatefulWidget {
  final StateDataBuilder<T> builder;
  final StateViewOptions options;
  final bool Function(T data)? isEmpty;
  final VoidCallback? onRetry;

  /// Called by pull to refresh (when `options.pullToRefresh` is set).
  /// `.future`: replaces the default silent reload. `.stream`: replaces the
  /// default re-subscribe. `.status`: required to enable pull to refresh.
  final Future<void> Function()? onRefresh;

  // Manual mode
  final ViewStatus? status;
  final T? data;
  final Object? error;

  // Future / Stream modes
  final Future<T> Function()? futureFactory;
  final Stream<T>? stream;

  /// Change this value to force a reload in future/stream mode.
  final Object? reloadKey;

  const StateView._({
    super.key,
    required this.builder,
    required this.options,
    this.isEmpty,
    this.onRetry,
    this.onRefresh,
    this.status,
    this.data,
    this.error,
    this.futureFactory,
    this.stream,
    this.reloadKey,
  });

  /// Loads from a [Future]. The factory is called again on retry.
  const StateView.future({
    Key? key,
    required Future<T> Function() future,
    required StateDataBuilder<T> builder,
    StateViewOptions options = const StateViewOptions(),
    bool Function(T data)? isEmpty,
    VoidCallback? onRetry,
    Future<void> Function()? onRefresh,
    Object? reloadKey,
  }) : this._(
          key: key,
          builder: builder,
          options: options,
          isEmpty: isEmpty,
          onRetry: onRetry,
          onRefresh: onRefresh,
          futureFactory: future,
          reloadKey: reloadKey,
        );

  /// Listens to a [Stream]. Pass a stable stream (do not create it in build).
  const StateView.stream({
    Key? key,
    required Stream<T> stream,
    required StateDataBuilder<T> builder,
    StateViewOptions options = const StateViewOptions(),
    bool Function(T data)? isEmpty,
    VoidCallback? onRetry,
    Future<void> Function()? onRefresh,
    Object? reloadKey,
  }) : this._(
          key: key,
          builder: builder,
          options: options,
          isEmpty: isEmpty,
          onRetry: onRetry,
          onRefresh: onRefresh,
          stream: stream,
          reloadKey: reloadKey,
        );

  /// You own the state (Provider, BLoC, Riverpod, GetX, ...).
  /// Just pass the current [status], [data] and [error].
  const StateView.status({
    Key? key,
    required ViewStatus status,
    required StateDataBuilder<T> builder,
    T? data,
    Object? error,
    StateViewOptions options = const StateViewOptions(),
    bool Function(T data)? isEmpty,
    VoidCallback? onRetry,
    Future<void> Function()? onRefresh,
  }) : this._(
          key: key,
          builder: builder,
          options: options,
          isEmpty: isEmpty,
          onRetry: onRetry,
          onRefresh: onRefresh,
          status: status,
          data: data,
          error: error,
        );

  @override
  State<StateView<T>> createState() => _StateViewState<T>();
}

class _StateViewState<T> extends State<StateView<T>> {
  ViewStatus _status = ViewStatus.loading;
  T? _data;
  Object? _error;
  bool _offline = false;
  int _token = 0;

  Timer? _successTimer;
  bool _successMsgActive = false;

  StreamSubscription<T>? _sub;
  NetworkMonitor? _net;

  StateViewOptions get _o => widget.options;
  bool get _isManual => widget.futureFactory == null && widget.stream == null;

  @override
  void initState() {
    super.initState();
    if (_o.checkConnectivity) _attachNetwork();
    _start(notify: false);
    if (_isManual && widget.status == ViewStatus.success) _enterSuccess();
  }

  @override
  void didUpdateWidget(covariant StateView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadKey != widget.reloadKey ||
        oldWidget.stream != widget.stream) {
      _start();
    }
    if (_isManual &&
        widget.status == ViewStatus.success &&
        oldWidget.status != ViewStatus.success) {
      _enterSuccess();
    }
  }

  @override
  void dispose() {
    _token++;
    _sub?.cancel();
    _detachNetwork();
    _successTimer?.cancel();
    super.dispose();
  }

  // ── Success message (message / message then content) ──────────────────────

  void _enterSuccess() {
    if (_o.successDisplay != SuccessDisplay.messageThenContent) return;
    _successTimer?.cancel();
    _successMsgActive = true;
    _successTimer = Timer(_o.successMessageDuration, () {
      if (mounted) setState(() => _successMsgActive = false);
    });
  }

  bool get _showSuccessMessage =>
      _o.successDisplay == SuccessDisplay.message ||
      (_o.successDisplay == SuccessDisplay.messageThenContent &&
          _successMsgActive);

  // ── Connectivity ──────────────────────────────────────────────────────────

  void _attachNetwork() {
    final m = NetworkMonitor.instance;
    _net = m;
    m.retain();
    m.addListener(_onNetwork);
    _offline = m.isOffline;
  }

  void _detachNetwork() {
    final m = _net;
    if (m == null) return;
    m.removeListener(_onNetwork);
    m.release();
    _net = null;
  }

  void _onNetwork() {
    final m = _net;
    if (!mounted || m == null) return;
    final off = m.isOffline;
    if (off == _offline) return;
    final wasShowingOffline = _resolve() == ViewStatus.offline;
    setState(() => _offline = off);
    if (!off && wasShowingOffline && _o.autoRetryOnReconnect) _retry();
  }

  // ── Data loading ──────────────────────────────────────────────────────────

  void _start({bool notify = true}) {
    _token++;
    _sub?.cancel();
    _sub = null;
    if (_isManual) return;

    void reset() {
      if (_data == null || widget.stream == null) _status = ViewStatus.loading;
      _error = null;
    }

    if (notify && mounted) {
      setState(reset);
    } else {
      reset();
    }

    if (widget.futureFactory != null) {
      _runFuture(_token);
    } else {
      _listen(_token);
    }
  }

  Future<void> _runFuture(int token) async {
    try {
      final result = await widget.futureFactory!();
      if (!mounted || token != _token) return;
      setState(() => _applyData(result));
    } catch (e) {
      if (!mounted || token != _token) return;
      setState(() {
        _error = e;
        _status = ViewStatus.error;
      });
      _net?.recheck();
    }
  }

  void _listen(int token) {
    _sub = widget.stream!.listen(
      (d) {
        if (!mounted || token != _token) return;
        setState(() => _applyData(d));
      },
      onError: (Object e) {
        if (!mounted || token != _token) return;
        setState(() {
          _error = e;
          _status = ViewStatus.error;
        });
      _net?.recheck();
      },
    );
  }

  void _applyData(T d) {
    final before = _status;
    _data = d;
    _error = null;
    _status = _checkEmpty(d) ? ViewStatus.empty : ViewStatus.success;
    if (_status == ViewStatus.success && before != ViewStatus.success) {
      _enterSuccess();
    }
  }

  bool _checkEmpty(T? d) {
    if (d == null) return true;
    if (widget.isEmpty != null) return widget.isEmpty!(d);
    if (d is Iterable) return d.isEmpty;
    if (d is Map) return d.isEmpty;
    if (d is String) return d.isEmpty;
    return false;
  }

  void _retry() {
    widget.onRetry?.call();
    if (!_isManual) _start();
  }

  // ── Resolve ───────────────────────────────────────────────────────────────

  T? get _currentData => _isManual ? widget.data : _data;
  Object? get _currentError => _isManual ? widget.error : _error;

  ViewStatus _resolve() {
    ViewStatus s;
    if (_isManual) {
      s = widget.status ?? ViewStatus.loading;
      if (s == ViewStatus.success && _checkEmpty(widget.data)) {
        s = ViewStatus.empty;
      }
    } else {
      s = _status;
    }
    if (s == ViewStatus.error && _offline && _o.checkConnectivity) {
      s = ViewStatus.offline;
    }
    return s;
  }

  // ── Views ─────────────────────────────────────────────────────────────────

  Widget _loading() {
    if (_o.loadingBuilder != null) return _o.loadingBuilder!(context);
    final style = _o.loadingStyle ?? StateViewConfig.defaultLoadingStyle;
    switch (style) {
      case LoadingStyle.shimmer:
        return Shimmer(
          baseColor: _o.shimmerBaseColor,
          highlightColor: _o.shimmerHighlightColor,
          period: _o.shimmerPeriod,
          direction: _o.shimmerDirection,
          child: _o.skeletonBuilder?.call(context) ??
              _o.skeleton ??
              const ShimmerList(),
        );
      case LoadingStyle.loader:
        return Center(
          child: AppLoader(
            source: _o.loader,
            size: _o.loaderSize ?? 80,
            message: _o.loadingMessage,
            messageStyle: _o.loadingMessageStyle,
          ),
        );
    }
  }

  /// Layers: this screen's config -> simple shortcuts -> global style -> default.
  StateMessageConfig _cfg(ViewStatus s) {
    final retry = _o.retryLabel ?? StateViewConfig.retryLabel;
    final StateMessageConfig builtin;
    final StateMessageConfig legacy;
    final StateMessageConfig? global;
    final StateMessageConfig? mine;

    switch (s) {
      case ViewStatus.empty:
        builtin = StateMessageConfig(
          visual: const StateVisual.icon(Icons.inbox_outlined),
          color: StateViewConfig.primaryColor,
          title: StateViewConfig.emptyTitle,
          message: StateViewConfig.emptyMessage,
        );
        legacy = StateMessageConfig(
          visual: _o.emptyIcon == null ? null : StateVisual.icon(_o.emptyIcon!),
          title: _o.emptyTitle,
          message: _o.emptyMessage,
          actionLabel: _o.emptyActionLabel,
        );
        global = StateViewConfig.emptyStyle;
        mine = _o.empty;
        break;
      case ViewStatus.error:
        builtin = StateMessageConfig(
          visual: const StateVisual.icon(Icons.error_outline_rounded),
          color: Colors.redAccent,
          title: StateViewConfig.errorTitle,
          message: StateViewConfig.errorMessage,
          actionLabel: retry,
          actionIcon: Icons.refresh_rounded,
        );
        legacy = StateMessageConfig(
          title: _o.errorTitle,
          message: _o.errorMessage,
        );
        global = StateViewConfig.errorStyle;
        mine = _o.error;
        break;
      case ViewStatus.offline:
        builtin = StateMessageConfig(
          visual: const StateVisual.icon(Icons.wifi_off_rounded),
          color: Colors.orange,
          title: StateViewConfig.offlineTitle,
          message: StateViewConfig.offlineMessage,
          actionLabel: retry,
          actionIcon: Icons.refresh_rounded,
        );
        legacy = StateMessageConfig(
          title: _o.offlineTitle,
          message: _o.offlineMessage,
        );
        global = StateViewConfig.offlineStyle;
        mine = _o.offline;
        break;
      case ViewStatus.success:
        builtin = StateMessageConfig(
          visual: const StateVisual.icon(Icons.check_circle_outline_rounded),
          color: Colors.green,
          title: StateViewConfig.successTitle,
          message: StateViewConfig.successMessage,
        );
        legacy = const StateMessageConfig();
        global = StateViewConfig.successStyle;
        mine = _o.success;
        break;
      case ViewStatus.loading:
        return const StateMessageConfig();
    }

    const none = StateMessageConfig();
    return (mine ?? none).merge(legacy.merge((global ?? none).merge(builtin)));
  }

  // ── Pull to refresh ───────────────────────────────────────────────────────

  bool get _refreshEnabled =>
      _o.pullToRefresh != null && (widget.onRefresh != null || !_isManual);

  Future<void> _doRefresh() async {
    final custom = widget.onRefresh;
    if (custom != null) {
      await custom();
      return;
    }
    if (widget.futureFactory != null) {
      await _reloadSilently();
    } else if (widget.stream != null) {
      _start(notify: false);
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }

  /// Reloads without showing the loading state. If it fails and there is
  /// already data, the data stays and `PullRefreshConfig.onError` is called.
  Future<void> _reloadSilently() async {
    final token = ++_token;
    try {
      final r = await widget.futureFactory!();
      if (!mounted || token != _token) return;
      setState(() => _applyData(r));
    } catch (e, st) {
      if (!mounted || token != _token) return;
      final hasData = _data != null &&
          (_status == ViewStatus.success || _status == ViewStatus.empty);
      if (hasData) {
        _o.pullToRefresh?.onError?.call(e, st);
      } else {
        setState(() {
          _error = e;
          _status = ViewStatus.error;
        });
      }
      _net?.recheck();
    }
  }

  /// A message view the user can pull down (the whole area is draggable).
  Widget _message(ViewStatus s) {
    if (!_refreshEnabled) {
      return StateMessageView.config(_cfg(s), onAction: _retry);
    }
    final msg =
        StateMessageView.config(_cfg(s), onAction: _retry, inline: true);
    return _o.pullToRefresh!.build(
      onRefresh: _doRefresh,
      child: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: c.hasBoundedHeight ? c.maxHeight : 0,
            ),
            child: Center(
              child: Padding(padding: const EdgeInsets.all(24), child: msg),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ViewStatus s) {
    switch (s) {
      case ViewStatus.loading:
        return _loading();
      case ViewStatus.success:
        if (_showSuccessMessage) {
          return StateMessageView.config(_cfg(s));
        }
        final content = widget.builder(context, _currentData as T);
        if (!_refreshEnabled) return content;
        return _o.pullToRefresh!.build(onRefresh: _doRefresh, child: content);
      case ViewStatus.empty:
        return _o.emptyBuilder?.call(context) ?? _message(s);
      case ViewStatus.error:
        return _o.errorBuilder?.call(context, _currentError, _retry) ??
            _message(s);
      case ViewStatus.offline:
        return _o.offlineBuilder?.call(context, _retry) ?? _message(s);
    }
  }

  static Widget _defaultTransition(Widget child, Animation<double> anim) {
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _resolve();
    final Object key =
        (s == ViewStatus.success && _showSuccessMessage) ? 'successMessage' : s;
    return AnimatedSwitcher(
      duration: _o.transitionDuration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: _o.transitionBuilder ?? _defaultTransition,
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: KeyedSubtree(key: ValueKey<Object>(key), child: _content(s)),
    );
  }
}
