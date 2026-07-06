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
    await NotificationService.init();
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    MonitorScheduler.tick();
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {}
}
