import 'dart:async';

import 'package:http/http.dart' as http;

import '../models/monitored_link.dart';

class CheckOutcome {
  final LinkStatus status;
  final int? responseMs;
  final String? error;

  CheckOutcome({required this.status, this.responseMs, this.error});
}

class LinkChecker {
  /// Performs an HTTP GET against [link.url], enforcing [link.timeoutMs] as
  /// the maximum time allowed for a response.
  ///
  /// - Response within the timeout and status 2xx/3xx -> [LinkStatus.online]
  /// - Response within the timeout but an error status  -> [LinkStatus.offline]
  /// - No response before the timeout elapses            -> [LinkStatus.slow]
  /// - Connection failure (DNS, refused, no network, ...) -> [LinkStatus.offline]
  static Future<CheckOutcome> check(MonitoredLink link) async {
    final stopwatch = Stopwatch()..start();
    try {
      final uri = Uri.parse(link.url);
      final response = await http
          .get(uri)
          .timeout(Duration(milliseconds: link.timeoutMs));
      stopwatch.stop();
      final elapsed = stopwatch.elapsedMilliseconds;

      if (response.statusCode >= 200 && response.statusCode < 400) {
        return CheckOutcome(status: LinkStatus.online, responseMs: elapsed);
      }
      return CheckOutcome(
        status: LinkStatus.offline,
        responseMs: elapsed,
        error: 'HTTP ${response.statusCode}',
      );
    } on TimeoutException {
      stopwatch.stop();
      return CheckOutcome(
        status: LinkStatus.slow,
        responseMs: stopwatch.elapsedMilliseconds,
        error: 'Tempo limite excedido (${link.timeoutMs}ms)',
      );
    } catch (e) {
      stopwatch.stop();
      return CheckOutcome(status: LinkStatus.offline, error: e.toString());
    }
  }
}
