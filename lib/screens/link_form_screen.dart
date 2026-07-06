import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/monitored_link.dart';

class LinkFormScreen extends StatefulWidget {
  final MonitoredLink? existing;

  const LinkFormScreen({super.key, this.existing});

  @override
  State<LinkFormScreen> createState() => _LinkFormScreenState();
}

class _LinkFormScreenState extends State<LinkFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;
  late final TextEditingController _timeoutController;
  late final TextEditingController _intervalController;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _urlController = TextEditingController(text: e?.url ?? 'https://');
    _timeoutController =
        TextEditingController(text: (e?.timeoutMs ?? 5000).toString());
    _intervalController =
        TextEditingController(text: (e?.intervalSeconds ?? 60).toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _timeoutController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    var url = _urlController.text.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final link = MonitoredLink(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      url: url,
      timeoutMs: int.parse(_timeoutController.text.trim()),
      intervalSeconds: int.parse(_intervalController.text.trim()),
      enabled: widget.existing?.enabled ?? true,
      status: widget.existing?.status ?? LinkStatus.unknown,
      lastResponseMs: widget.existing?.lastResponseMs,
      lastCheckedAt: widget.existing?.lastCheckedAt,
      lastError: widget.existing?.lastError,
    );

    Navigator.of(context).pop(link);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar link' : 'Novo link')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL',
                hintText: 'https://exemplo.com',
              ),
              keyboardType: TextInputType.url,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Informe uma URL';
                final candidate = v.trim().startsWith('http')
                    ? v.trim()
                    : 'https://${v.trim()}';
                final uri = Uri.tryParse(candidate);
                if (uri == null || uri.host.isEmpty) return 'URL inválida';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _timeoutController,
              decoration: const InputDecoration(
                labelText: 'Tempo máximo de resposta (ms)',
                hintText: 'Ex: 5000',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                if (n == null || n <= 0) return 'Informe um valor em ms maior que 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _intervalController,
              decoration: const InputDecoration(
                labelText: 'Intervalo entre verificações (segundos)',
                hintText: 'Ex: 60',
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse(v?.trim() ?? '');
                if (n == null || n <= 0) {
                  return 'Informe um intervalo em segundos maior que 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Salvar alterações' : 'Adicionar link'),
            ),
          ],
        ),
      ),
    );
  }
}
