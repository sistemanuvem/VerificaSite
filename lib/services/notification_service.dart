import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:local_notifier/local_notifier.dart';

import '../models/monitored_link.dart';

/// Shows system notifications when a monitored link goes down, becomes slow
/// or recovers.
///
/// Android uses `flutter_local_notifications`. Windows uses `local_notifier`,
/// since `flutter_local_notifications` does not support the Windows platform.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _androidPlugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    if (Platform.isAndroid) {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidSettings);
      await _androidPlugin.initialize(settings);
    } else if (Platform.isWindows) {
      await localNotifier.setup(
        appName: 'VerificaSite',
        shortcutPolicy: ShortcutPolicy.requireCreate,
      );
    }

    _initialized = true;
  }

  static Future<void> notifyStatusChange(MonitoredLink link) async {
    if (!_initialized) await init();

    final (title, body) = _messageFor(link);
    if (title == null) return;

    if (Platform.isAndroid) {
      final notificationId = link.id.hashCode & 0x7fffffff;
      await _androidPlugin.show(
        notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'verifica_site_alerts',
            'Alertas de Monitoramento',
            channelDescription:
                'Notificações de status dos links monitorados',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } else if (Platform.isWindows) {
      final notification = LocalNotification(title: title, body: body);
      await notification.show();
    }
  }

  static (String?, String) _messageFor(MonitoredLink link) {
    switch (link.status) {
      case LinkStatus.offline:
        return (
          '${link.name} está offline',
          link.lastError ?? 'Não foi possível acessar ${link.url}',
        );
      case LinkStatus.slow:
        return (
          '${link.name} está demorando para responder',
          'Tempo limite de ${link.timeoutMs}ms excedido'
              '${link.lastResponseMs != null ? ' (resposta em ${link.lastResponseMs}ms)' : ''}',
        );
      case LinkStatus.online:
        return (
          '${link.name} voltou a ficar online',
          'Tempo de resposta: ${link.lastResponseMs}ms',
        );
      case LinkStatus.unknown:
        return (null, '');
    }
  }
}
