import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../data/m3u_parser.dart';
import '../data/store.dart';
import '../data/xtream_client.dart';
import '../models/media.dart';
import 'file_reader.dart';

class AppState extends ChangeNotifier {
  final _store = Store();

  List<PlaylistSource> sources = [PlaylistSource.demo];
  PlaylistSource active = PlaylistSource.demo;
  List<MediaItem> items = [];
  Set<String> favorites = {};
  Map<String, int> positions = {};
  bool loading = true;
  String? error;
  int _request = 0;

  Future<void> init() async {
    try {
      sources = [PlaylistSource.demo, ...await _store.sources()];
      favorites = await _store.favorites();
      positions = await _store.positions();
      final id = await _store.activeSource();
      active = sources.firstWhere((s) => s.id == id,
          orElse: () => PlaylistSource.demo);
    } catch (e) {
      debugPrint('No se pudo leer la configuración: $e');
    }
    await load();
  }

  Future<void> load() async {
    final request = ++_request;
    final source = active;
    loading = true;
    error = null;
    items = [];
    notifyListeners();
    try {
      final result = await _fetch(source);
      if (request != _request) return;
      items = result;
      if (items.isEmpty) error = 'La lista no tiene contenido';
    } catch (e) {
      if (request != _request) return;
      // Los errores de red incluyen la URL: no se muestran las credenciales.
      error = 'No se pudo cargar "${source.name}". Revisa los datos y tu conexión.';
    }
    loading = false;
    notifyListeners();
  }

  Future<List<MediaItem>> _fetch(PlaylistSource s) async {
    switch (s.type) {
      case SourceType.demo:
        return parseM3u(await rootBundle.loadString('assets/demo.m3u'));
      case SourceType.m3uUrl:
        final res = await http
            .get(Uri.parse(s.location))
            .timeout(const Duration(seconds: 40));
        if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
        return parseM3u(utf8.decode(res.bodyBytes, allowMalformed: true));
      case SourceType.m3uFile:
        return parseM3u(await readTextFile(s.location));
      case SourceType.xtream:
        return XtreamClient(s).loadAll();
    }
  }

  Future<void> select(PlaylistSource source) async {
    active = source;
    await _store.saveActiveSource(source.id);
    await load();
  }

  Future<void> addSource(PlaylistSource source) async {
    sources = [...sources, source];
    await _store.saveSources(sources.skip(1).toList());
    await select(source);
  }

  Future<void> removeSource(PlaylistSource source) async {
    if (source.id == PlaylistSource.demo.id) return;
    sources = sources.where((s) => s.id != source.id).toList();
    await _store.saveSources(sources.skip(1).toList());
    if (active.id == source.id) {
      await select(PlaylistSource.demo);
    } else {
      notifyListeners();
    }
  }

  String _key(MediaItem item) => '${active.id}|${item.id}';

  bool isFavorite(MediaItem item) => favorites.contains(_key(item));

  void toggleFavorite(MediaItem item) {
    final key = _key(item);
    if (!favorites.remove(key)) favorites.add(key);
    _store.saveFavorites(favorites);
    notifyListeners();
  }

  int positionOf(MediaItem item) => positions[_key(item)] ?? 0;

  void savePosition(MediaItem item, Duration position, Duration duration) {
    if (item.kind == MediaKind.live || duration.inSeconds == 0) return;
    final finished = position.inSeconds > duration.inSeconds * 0.95;
    if (finished || position.inSeconds < 10) {
      positions.remove(_key(item));
    } else {
      positions[_key(item)] = position.inSeconds;
    }
    _store.savePositions(positions);
    notifyListeners();
  }
}
