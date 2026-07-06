import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import 'foreground_task_handler.dart';
import 'monitor_scheduler.dart';

/// Starts/stops link monitoring using the right mechanism per platform:
/// - Android: a foreground service, so checks and notifications keep
///   happening even after the app UI is closed (shows a persistent
///   notification, which Android requires for foreground services).
/// - Windows: a plain periodic [Timer] in the running process. The process
///   itself is kept alive by minimizing to the system tray instead of
///   exiting when the window is closed.
class MonitorController {
  static Timer? _windowsTimer;

  static void initAndroidTaskOptions() {
    if (!Platform.isAndroid) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'verifica_site_monitor',
        channelName: 'Monitoramento VerificaSite',
        channelDescription:
            'Mantém o monitoramento de links ativo em segundo plano.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(1000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  static Future<bool> isRunning() async {
    if (Platform.isAndroid) {
      return FlutterForegroundTask.isRunningService;
    }
    return _windowsTimer != null;
  }

  static Future<void> start() async {
    if (Platform.isAndroid) {
      if (await FlutterForegroundTask.isRunningService) return;
      await FlutterForegroundTask.startService(
        serviceId: 256,
        notificationTitle: 'VerificaSite',
        notificationText: 'Monitorando seus links em segundo plano',
        callback: monitorTaskStartCallback,
      );
    } else {
      _windowsTimer ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => MonitorScheduler.tick(),
      );
    }
  }

  static Future<void> stop() async {
    if (Platform.isAndroid) {
      await FlutterForegroundTask.stopService();
    } else {
      _windowsTimer?.cancel();
      _windowsTimer = null;
    }
  }
}
