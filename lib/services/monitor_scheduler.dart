import '../models/monitored_link.dart';
import 'link_checker.dart';
import 'link_repository.dart';
import 'notification_service.dart';

/// Checks every enabled link that is due, and notifies on relevant status
/// transitions. Runs identically whether driven by a plain [Timer] (Windows,
/// or the Android UI isolate) or by the Android foreground task's repeat
/// event — it just needs [LinkRepository] and [NotificationService] to be
/// usable from the calling isolate.
class MonitorScheduler {
  static bool _tickInProgress = false;

  static Future<void> tick() async {
    if (_tickInProgress) return;
    _tickInProgress = true;
    try {
      final links = await LinkRepository.getAll();
      final now = DateTime.now();

      for (final link in links) {
        if (!link.enabled) continue;

        final due = link.lastCheckedAt == null ||
            now.difference(link.lastCheckedAt!).inSeconds >=
                link.intervalSeconds;
        if (!due) continue;

        final previousStatus = link.status;
        final outcome = await LinkChecker.check(link);

        link.status = outcome.status;
        link.lastResponseMs = outcome.responseMs;
        link.lastCheckedAt = DateTime.now();
        link.lastError = outcome.error;
        await LinkRepository.upsert(link);

        if (outcome.status != previousStatus) {
          final isBad = outcome.status == LinkStatus.offline ||
              outcome.status == LinkStatus.slow;
          final wasBad = previousStatus == LinkStatus.offline ||
              previousStatus == LinkStatus.slow;
          if (isBad || (outcome.status == LinkStatus.online && wasBad)) {
            await NotificationService.notifyStatusChange(link);
          }
        }
      }
    } finally {
      _tickInProgress = false;
    }
  }
}
