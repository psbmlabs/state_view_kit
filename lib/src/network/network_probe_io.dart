import 'dart:async';
import 'dart:io';


/// True as soon as ANY host accepts a TCP connection (all run at the same
/// time). No DNS involved, so there is no cache to give a wrong answer, and
/// with no route it fails almost instantly.
Future<bool> tcpReachable(List<String> hosts, int port, Duration timeout) {
  if (hosts.isEmpty) return Future.value(true);
  final completer = Completer<bool>();
  var pending = hosts.length;
  for (final h in hosts) {
    Socket.connect(h, port, timeout: timeout).then<bool>((socket) {
      socket.destroy();
      return true;
    }, onError: (Object _) => false).then((ok) {
      if (ok && !completer.isCompleted) completer.complete(true);
      pending--;
      if (pending == 0 && !completer.isCompleted) completer.complete(false);
    });
  }
  return completer.future;
}

/// True as soon as ANY host resolves (all lookups run at the same time).
Future<bool> dnsReachable(List<String> hosts, Duration timeout) {
  if (hosts.isEmpty) return Future.value(true);
  final completer = Completer<bool>();
  var pending = hosts.length;
  for (final h in hosts) {
    InternetAddress.lookup(h)
        .timeout(timeout)
        .then<bool>(
          (r) => r.isNotEmpty && r.first.rawAddress.isNotEmpty,
          onError: (Object _) => false,
        )
        .then((ok) {
      if (ok && !completer.isCompleted) completer.complete(true);
      pending--;
      if (pending == 0 && !completer.isCompleted) completer.complete(false);
    });
  }
  return completer.future;
}

/// A tiny HEAD request. Good when DNS works but the internet is blocked.
Future<bool> httpReachable(String url, Duration timeout) async {
  final client = HttpClient()..connectionTimeout = timeout;
  try {
    final req = await client.headUrl(Uri.parse(url)).timeout(timeout);
    final res = await req.close().timeout(timeout);
    await res.drain<void>();
    return res.statusCode >= 200 && res.statusCode < 400;
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}
