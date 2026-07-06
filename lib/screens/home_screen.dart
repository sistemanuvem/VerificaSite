import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/monitored_link.dart';
import '../services/link_repository.dart';
import '../services/monitor_controller.dart';
import '../widgets/link_tile.dart';
import 'link_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _monitoringPrefKey = 'monitoring_enabled';

  List<MonitoredLink> _links = [];
  bool _monitoringEnabled = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 1), (_) => _reload());
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.status;
      if (!status.isGranted) {
        await Permission.notification.request();
      }

      // Without this, many Android OEMs (Xiaomi, Samsung, etc.) throttle or
      // fully cut network access for a background/foreground-service app
      // once the system decides it's "inactive", even though the service
      // itself keeps running — link checks then fail with connection
      // errors for every site, not just misconfigured ones.
      if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
        await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      }
    }

    final prefs = await SharedPreferences.getInstance();
    _monitoringEnabled = prefs.getBool(_monitoringPrefKey) ?? true;
    if (_monitoringEnabled) {
      await MonitorController.start();
    }
    await _reload();
  }

  Future<void> _reload() async {
    final links = await LinkRepository.getAll();
    if (!mounted) return;
    setState(() => _links = links);
  }

  Future<void> _toggleMonitoring(bool value) async {
    setState(() => _monitoringEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_monitoringPrefKey, value);
    if (value) {
      await MonitorController.start();
    } else {
      await MonitorController.stop();
    }
  }

  Future<void> _addLink() async {
    final result = await Navigator.of(context).push<MonitoredLink>(
      MaterialPageRoute(builder: (_) => const LinkFormScreen()),
    );
    if (result != null) {
      await LinkRepository.upsert(result);
      await _reload();
    }
  }

  Future<void> _editLink(MonitoredLink link) async {
    final result = await Navigator.of(context).push<MonitoredLink>(
      MaterialPageRoute(builder: (_) => LinkFormScreen(existing: link)),
    );
    if (result != null) {
      await LinkRepository.upsert(result);
      await _reload();
    }
  }

  Future<void> _deleteLink(MonitoredLink link) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover link'),
        content: Text('Remover "${link.name}" do monitoramento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await LinkRepository.delete(link.id);
      await _reload();
    }
  }

  Future<void> _toggleLinkEnabled(MonitoredLink link, bool value) async {
    link.enabled = value;
    await LinkRepository.upsert(link);
    await _reload();
  }

  /// Persistent (non-dismissible) error banner: stays on screen for as long
  /// as at least one enabled link is offline/slow, instead of a toast that
  /// disappears before the user notices it.
  Widget _buildErrorBanner() {
    final problemLinks = _links
        .where((l) =>
            l.enabled &&
            (l.status == LinkStatus.offline || l.status == LinkStatus.slow))
        .toList();
    if (problemLinks.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      color: theme.colorScheme.errorContainer,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
              const SizedBox(width: 8),
              Text(
                problemLinks.length == 1
                    ? '1 link com problema'
                    : '${problemLinks.length} links com problema',
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: theme.colorScheme.onErrorContainer),
              ),
            ],
          ),
          for (final link in problemLinks)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 28),
              child: Text(
                '${link.name}: ${link.lastError ?? "sem resposta"}',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onErrorContainer),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VerificaSite'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Text(_monitoringEnabled ? 'Monitorando' : 'Pausado'),
                Switch(
                  value: _monitoringEnabled,
                  onChanged: _toggleMonitoring,
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildErrorBanner(),
          Expanded(
            child: _links.isEmpty
                ? const Center(
                    child: Text(
                        'Nenhum link cadastrado.\nToque em + para adicionar.',
                        textAlign: TextAlign.center),
                  )
                : ListView.builder(
                    itemCount: _links.length,
                    itemBuilder: (context, index) {
                      final link = _links[index];
                      return LinkTile(
                        link: link,
                        onTap: () => _editLink(link),
                        onDelete: () => _deleteLink(link),
                        onToggleEnabled: (v) => _toggleLinkEnabled(link, v),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addLink,
        child: const Icon(Icons.add),
      ),
    );
  }
}
