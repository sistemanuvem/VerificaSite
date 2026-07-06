import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'monitor_scheduler.dart';
import 'notification_service.dart';

/// Entry point for the Android foreground service isolate.
/// Must stay a top-level (or static) function.
@pragma('vm:entry-point')
void monitorTaskStartCallback() {
  FlutterForegroundTask.setTaskHandler(MonitorTaskHandler());
}

/// Runs inside the Android foreground service's own isolate, so it keeps
/// checking links even when the app UI is closed. It re-initializes the
/// notification plugin because this isolate does not share memory with
/// the main UI isolate.
class MonitorTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    try {
      await NotificationService.init();
    } catch (_) {
      // Even if notifications fail to initialize, keep the service alive
      // so link checks (and status updates in the UI) keep working.
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Fire-and-forget, but MonitorScheduler.tick() already guards its own
    // errors internally so this never throws back into the service host.
    MonitorScheduler.tick();
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {}
}
