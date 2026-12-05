import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

import 'network_probe_stub.dart'
    if (dart.library.io) 'network_probe_io.dart' as impl;

/// The internet state.
enum NetworkStatus {
  /// Not checked yet (treated as online so the UI does not flash "offline").
  unknown,
  online,
  offline,
}

/// Ready-made reachability checks for [NetworkMonitorOptions.probe].
class NetworkProbes {
  NetworkProbes._();

  /// A TCP connection to public IPs (default). The fastest and lightest:
  /// no DNS, no HTTP, no data. Fails almost instantly when there is no route.
  static Future<bool> Function() tcp({
    List<String> hosts = const ['1.1.1.1', '8.8.8.8'],
    int port = 443,
    Duration timeout = const Duration(seconds: 2),
  }) =>
      () => impl.tcpReachable(hosts, port, timeout);

  /// Resolves public hostnames.
  static Future<bool> Function() dns({
    List<String> hosts = const ['google.com', 'cloudflare.com'],
    Duration timeout = const Duration(seconds: 2),
  }) =>
      () => impl.dnsReachable(hosts, timeout);

  /// A tiny HEAD request to [url] (default: Google's 204 endpoint).
  static Future<bool> Function() http({
    String url = 'https://clients3.google.com/generate_204',
    Duration timeout = const Duration(seconds: 3),
  }) =>
      () => impl.httpReachable(url, timeout);
}

/// How the monitor behaves.
class NetworkMonitorOptions {
  /// true: besides the network interface, really check that the internet is
  /// reachable (catches "Wi-Fi without internet"). false: interface only
  /// (cheapest).
  final bool verifyInternet;

  /// Your own check. Default: [NetworkProbes.tcp].
  final Future<bool> Function()? probe;

  /// The network interface disappeared (Wi-Fi / data off, airplane mode):
  /// wait this long, look once more, then report offline. Default 300 ms.
  /// `Duration.zero` = report at the very same moment.
  final Duration interfaceLostDelay;

  /// Wi-Fi / data is on but the internet check failed: wait this long, check
  /// again, then report offline. Default 1.2 s.
  final Duration confirmOfflineAfter;

  /// Retries in the "connected but no internet" case, foreground only.
  /// Delays grow step by step. Empty list = no retries.
  final List<Duration> retryBackoff;

  /// OPTIONAL. While online and in the foreground, check every [heartbeat].
  /// It catches a silently dead connection (router lost its uplink) without
  /// waiting for a failed request. Costs a little battery, so it is off by
  /// default.
  final Duration? heartbeat;

  /// Stop listening and checking while the app is in the background and check
  /// again the moment it comes back (saves battery).
  final bool pauseInBackground;

  const NetworkMonitorOptions({
    this.verifyInternet = true,
    this.probe,
    this.interfaceLostDelay = const Duration(milliseconds: 300),
    this.confirmOfflineAfter = const Duration(milliseconds: 1200),
    this.retryBackoff = const [
      Duration(seconds: 3),
      Duration(seconds: 6),
      Duration(seconds: 12),
      Duration(seconds: 30),
    ],
    this.heartbeat,
    this.pauseInBackground = true,
  });

  /// Reports the loss as fast as possible, no waiting. A very short network
  /// switch (Wi-Fi to mobile) may flash the offline UI for a moment.
  const NetworkMonitorOptions.instant({this.heartbeat})
      : verifyInternet = true,
        probe = null,
        interfaceLostDelay = Duration.zero,
        confirmOfflineAfter = Duration.zero,
        retryBackoff = const [
          Duration(seconds: 2),
          Duration(seconds: 4),
          Duration(seconds: 8),
          Duration(seconds: 16),
        ],
        pauseInBackground = true;

  /// The cheapest: network interface only, no internet checks, no retries.
  const NetworkMonitorOptions.batterySaver()
      : verifyInternet = false,
        probe = null,
        interfaceLostDelay = const Duration(seconds: 1),
        confirmOfflineAfter = const Duration(seconds: 3),
        retryBackoff = const [],
        heartbeat = null,
        pauseInBackground = true;
}

/// One shared, battery-friendly internet monitor.
///
/// * Online: **no timers, no polling** (unless you set a `heartbeat`).
/// * Wi-Fi / data switched off: reported after `interfaceLostDelay`
///   (300 ms by default) - no polling.
/// * Interface up but no internet: a few foreground retries with backoff.
/// * Background: everything is paused; on resume it checks right away.
/// * Reference counted: it runs only while something uses it
///   (`retain()` / `release()`), so nothing leaks.
class NetworkMonitor extends ChangeNotifier with WidgetsBindingObserver {
  NetworkMonitor({
    NetworkMonitorOptions options = const NetworkMonitorOptions(),
    Connectivity? connectivity,
  })  : _options = options,
        _connectivity = connectivity ?? Connectivity();

  /// The shared monitor used by [NetworkGuard] and [StateView].
  static final NetworkMonitor instance = NetworkMonitor();

  /// Configure the shared monitor once, before `runApp`.
  static void configure(NetworkMonitorOptions options) {
    instance._options = options;
  }

  NetworkMonitorOptions _options;
  NetworkMonitorOptions get options => _options;

  final Connectivity _connectivity;

  NetworkStatus _status = NetworkStatus.unknown;
  DateTime? _offlineSince;

  StreamSubscription<List<ConnectivityResult>>? _sub;
  Timer? _graceTimer;
  Timer? _retryTimer;
  Timer? _heartbeatTimer;
  Future<bool>? _inflightRecheck;

  int _refs = 0;
  int _token = 0;
  int _backoffIndex = 0;
  bool _started = false;
  bool _foreground = true;
  bool _disposed = false;

  final StreamController<NetworkStatus> _controller =
      StreamController<NetworkStatus>.broadcast();

  NetworkStatus get status => _status;
  bool get isOnline => _status == NetworkStatus.online;
  bool get isOffline => _status == NetworkStatus.offline;

  /// When the current offline period began (null while online).
  DateTime? get offlineSince => _offlineSince;

  /// Emits only when the status really changes.
  Stream<NetworkStatus> get onStatusChange => _controller.stream;

  // ── Lifecycle (reference counted) ─────────────────────────────────────────

  /// Call when you start using the monitor. Pair with [release].
  void retain() {
    _refs++;
    if (_refs == 1) start();
  }

  /// Call when you stop using it. The last release stops everything.
  void release() {
    if (_refs > 0) _refs--;
    if (_refs == 0) stop();
  }

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _foreground = true;
    WidgetsBinding.instance.addObserver(this);
    _listen();
    _evaluate();
  }

  void stop() {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _cancelWork();
  }

  void _cancelWork() {
    _token++;
    _sub?.cancel();
    _sub = null;
    _graceTimer?.cancel();
    _graceTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _listen() {
    if (_sub != null) return;
    _sub = _connectivity.onConnectivityChanged.listen(
      (results) => _evaluate(known: results),
      onError: (Object _) => _evaluate(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_started) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _foreground = true;
        _listen();
        _evaluate();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        _foreground = false;
        if (_options.pauseInBackground) _cancelWork();
        break;
      case AppLifecycleState.inactive:
        break;
    }
  }

  // ── Checking ──────────────────────────────────────────────────────────────

  Future<bool> _probe() async {
    try {
      final fn = _options.probe ?? NetworkProbes.tcp();
      return await fn().timeout(const Duration(seconds: 5), onTimeout: () => false);
    } catch (_) {
      return false;
    }
  }

  Future<({bool hasInterface, bool hasInternet})> _snapshot(
      [List<ConnectivityResult>? known]) async {
    List<ConnectivityResult> r;
    try {
      r = known ?? await _connectivity.checkConnectivity();
    } catch (_) {
      r = const [ConnectivityResult.other];
    }
    final iface = r.isNotEmpty && r.any((e) => e != ConnectivityResult.none);
    if (!iface) return (hasInterface: false, hasInternet: false);
    if (!_options.verifyInternet) return (hasInterface: true, hasInternet: true);
    return (hasInterface: true, hasInternet: await _probe());
  }

  Future<void> _evaluate({List<ConnectivityResult>? known}) async {
    if (!_started) return;
    final token = ++_token;
    _graceTimer?.cancel();
    _retryTimer?.cancel();
    _heartbeatTimer?.cancel();

    final snap = await _snapshot(known);
    if (token != _token || !_started) return;

    if (snap.hasInternet) {
      _backoffIndex = 0;
      _set(NetworkStatus.online);
      _scheduleHeartbeat();
      return;
    }

    if (_status == NetworkStatus.offline) {
      // Already offline: nothing to confirm, just keep trying if sensible.
      _scheduleRetry(snap.hasInterface);
      return;
    }

    // Looks offline. No interface = the OS itself says "no network": short
    // wait only. Interface up but the check failed: slightly longer.
    final delay =
        snap.hasInterface ? _options.confirmOfflineAfter : _options.interfaceLostDelay;

    Future<void> confirm() async {
      if (token != _token || !_started) return;
      final again = await _snapshot();
      if (token != _token || !_started) return;
      if (again.hasInternet) {
        _backoffIndex = 0;
        _set(NetworkStatus.online);
        _scheduleHeartbeat();
      } else {
        _set(NetworkStatus.offline);
        _scheduleRetry(again.hasInterface);
      }
    }

    if (delay == Duration.zero) {
      _set(NetworkStatus.offline);
      _scheduleRetry(snap.hasInterface);
      return;
    }
    _graceTimer = Timer(delay, confirm);
  }

  /// Retries only when an interface is up (e.g. Wi-Fi without internet), only
  /// in the foreground. With no interface we simply wait for the system event.
  void _scheduleRetry(bool hasInterface) {
    _retryTimer?.cancel();
    if (!hasInterface || !_foreground || !_started) return;
    final list = _options.retryBackoff;
    if (list.isEmpty) return;
    final delay = list[_backoffIndex < list.length ? _backoffIndex : list.length - 1];
    _backoffIndex++;
    _retryTimer = Timer(delay, _evaluate);
  }

  void _scheduleHeartbeat() {
    _heartbeatTimer?.cancel();
    final h = _options.heartbeat;
    if (h == null || !_started || !_foreground || _status != NetworkStatus.online) {
      return;
    }
    _heartbeatTimer = Timer(h, _evaluate);
  }

  /// For demos and tests: pretend the internet is `online` / `offline` right
  /// now, so you can see your design without touching Wi-Fi. The next real
  /// check (for example the Retry button) replaces it with the real status.
  void simulate(NetworkStatus status) => _set(status);

  /// Tell the monitor a request just failed (put it in your Dio / http error
  /// handler). It checks right away instead of waiting for a system event.
  void reportFailure() {
    if (_started) recheck();
  }

  /// Checks right now (no waiting) and updates the status.
  /// Many callers at the same time share one check.
  Future<bool> recheck() => _inflightRecheck ??= _doRecheck().whenComplete(() {
        _inflightRecheck = null;
      });

  Future<bool> _doRecheck() async {
    final snap = await _snapshot();
    if (_disposed) return snap.hasInternet;
    if (_started) {
      _token++;
      _graceTimer?.cancel();
      _retryTimer?.cancel();
      if (snap.hasInternet) {
        _backoffIndex = 0;
        _set(NetworkStatus.online);
        _scheduleHeartbeat();
      } else {
        _set(NetworkStatus.offline);
        _scheduleRetry(snap.hasInterface);
      }
    }
    return snap.hasInternet;
  }

  void _set(NetworkStatus next) {
    if (_disposed || next == _status) return;
    _status = next;
    _offlineSince = next == NetworkStatus.offline ? DateTime.now() : null;
    notifyListeners();
    if (!_controller.isClosed) _controller.add(next);
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    _controller.close();
    super.dispose();
  }
}
