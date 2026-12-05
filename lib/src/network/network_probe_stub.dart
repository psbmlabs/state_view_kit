// Web: dart:io is not available, so only the browser/OS connectivity is used.
Future<bool> tcpReachable(List<String> hosts, int port, Duration timeout) async => true;
Future<bool> dnsReachable(List<String> hosts, Duration timeout) async => true;
Future<bool> httpReachable(String url, Duration timeout) async => true;
