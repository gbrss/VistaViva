import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../models/media.dart';
import '../state/app_state.dart';

class SourcesScreen extends StatefulWidget {
  const SourcesScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends State<SourcesScreen> {
  SourceType _type = SourceType.m3uUrl;
  final _name = TextEditingController();
  final _location = TextEditingController();
  final _user = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _location, _user, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickFile() async {
    final file = await openFile();
    if (file != null) setState(() => _location.text = file.path);
  }

  Future<void> _save() async {
    final incomplete = _location.text.trim().isEmpty ||
        (_type == SourceType.xtream &&
            (_user.text.isEmpty || _password.text.isEmpty));
    if (incomplete) {
      setState(() => _error = 'Faltan datos');
      return;
    }
    final navigator = Navigator.of(context);
    widget.state.addSource(PlaylistSource(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim().isEmpty ? 'Mi lista' : _name.text.trim(),
      type: _type,
      location: _location.text.trim(),
      username: _user.text.trim(),
      password: _password.text,
    ));
    navigator.pop();
  }

  Widget _field(TextEditingController c, String label, {bool secret = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          obscureText: secret,
          decoration: InputDecoration(
              labelText: label, border: const OutlineInputBorder()),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mis listas')),
        body: ListenableBuilder(
          listenable: widget.state,
          builder: (context, _) =>
              ListView(padding: const EdgeInsets.all(16), children: [
            for (final s in widget.state.sources)
              ListTile(
                leading: Icon(s.id == widget.state.active.id
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined),
                title: Text(s.name),
                onTap: () => widget.state.select(s),
                trailing: s.type == SourceType.demo
                    ? null
                    : IconButton(
                        tooltip: 'Eliminar',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => widget.state.removeSource(s),
                      ),
              ),
            const Divider(height: 32),
            Text('Agregar lista',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text(
                'Usa solo listas de proveedores con derechos sobre lo que transmiten.'),
            const SizedBox(height: 12),
            SegmentedButton<SourceType>(
              segments: const [
                ButtonSegment(
                    value: SourceType.m3uUrl, label: Text('M3U URL')),
                ButtonSegment(value: SourceType.m3uFile, label: Text('Archivo')),
                ButtonSegment(value: SourceType.xtream, label: Text('Xtream')),
              ],
              selected: {_type},
              onSelectionChanged: (v) => setState(() {
                _type = v.first;
                _location.clear();
              }),
            ),
            const SizedBox(height: 16),
            _field(_name, 'Nombre'),
            if (_type == SourceType.m3uFile)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: Text(_location.text.isEmpty
                      ? 'Elegir archivo M3U'
                      : _location.text.split(RegExp(r'[/\\]')).last),
                ),
              )
            else
              _field(_location,
                  _type == SourceType.xtream ? 'Servidor' : 'URL de la lista'),
            if (_type == SourceType.xtream) ...[
              _field(_user, 'Usuario'),
              _field(_password, 'Contraseña', secret: true),
            ],
            if (_error != null) Text(_error!),
            FilledButton(onPressed: _save, child: const Text('Guardar')),
          ]),
        ),
      );
}
