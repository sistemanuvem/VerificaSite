import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/monitored_link.dart';

class LinkTile extends StatelessWidget {
  final MonitoredLink link;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleEnabled;

  const LinkTile({
    super.key,
    required this.link,
    required this.onTap,
    required this.onDelete,
    required this.onToggleEnabled,
  });

  Color _statusColor() {
    switch (link.status) {
      case LinkStatus.online:
        return Colors.green;
      case LinkStatus.slow:
        return Colors.orange;
      case LinkStatus.offline:
        return Colors.red;
      case LinkStatus.unknown:
        return Colors.grey;
    }
  }

  String _statusLabel() {
    switch (link.status) {
      case LinkStatus.online:
        return 'Online${link.lastResponseMs != null ? ' • ${link.lastResponseMs}ms' : ''}';
      case LinkStatus.slow:
        return 'Lento${link.lastResponseMs != null ? ' • ${link.lastResponseMs}ms' : ''}';
      case LinkStatus.offline:
        return 'Offline${link.lastError != null ? ' • ${link.lastError}' : ''}';
      case LinkStatus.unknown:
        return 'Aguardando primeira verificação';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastChecked = link.lastCheckedAt;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _statusColor(),
          radius: 8,
        ),
        title: Text(link.name, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(link.url, overflow: TextOverflow.ellipsis),
            Text(_statusLabel(), style: Theme.of(context).textTheme.bodySmall),
            Text(
              'Intervalo: ${link.intervalSeconds}s • Timeout: ${link.timeoutMs}ms'
              '${lastChecked != null ? ' • Última checagem: ${DateFormat('HH:mm:ss').format(lastChecked)}' : ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(value: link.enabled, onChanged: onToggleEnabled),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
