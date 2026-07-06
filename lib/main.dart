import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'screens/home_screen.dart';
import 'services/monitor_controller.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterForegroundTask.initCommunicationPort();
  MonitorController.initAndroidTaskOptions();
  await NotificationService.init();

  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
    await windowManager.waitUntilReadyToShow(
      const WindowOptions(
        size: Size(480, 720),
        minimumSize: Size(400, 500),
        center: true,
        title: 'VerificaSite',
      ),
      () async {
        await windowManager.show();
        await windowManager.focus();
      },
    );
    await windowManager.setPreventClose(true);

    await trayManager.setIcon('assets/tray_icon.ico');
    await trayManager.setToolTip('VerificaSite - Monitor de Links');
    await trayManager.setContextMenu(
      Menu(items: [
        MenuItem(key: 'show', label: 'Abrir'),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: 'Sair'),
      ]),
    );
  }

  runApp(const VerificaSiteApp());
}

class VerificaSiteApp extends StatefulWidget {
  const VerificaSiteApp({super.key});

  @override
  State<VerificaSiteApp> createState() => _VerificaSiteAppState();
}

class _VerificaSiteAppState extends State<VerificaSiteApp>
    with WindowListener, TrayListener {
  @override
  void initState() {
    super.initState();
    if (Platform.isWindows) {
      windowManager.addListener(this);
      trayManager.addListener(this);
    }
  }

  @override
  void dispose() {
    if (Platform.isWindows) {
      windowManager.removeListener(this);
      trayManager.removeListener(this);
    }
    super.dispose();
  }

  // Closing the window hides it to the system tray instead of exiting the
  // process, so link monitoring keeps running in the background.
  @override
  void onWindowClose() async {
    final isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();
    }
  }

  @override
  void onTrayIconMouseDown() {
    windowManager.show();
    windowManager.focus();
  }

  // Right-click shows the context menu (Abrir / Sair) — tray_manager does
  // not do this automatically, it must be triggered explicitly.
  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) async {
    switch (menuItem.key) {
      case 'show':
        await windowManager.show();
        await windowManager.focus();
        break;
      case 'exit':
        await MonitorController.stop();
        await windowManager.setPreventClose(false);
        await windowManager.destroy();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VerificaSite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
