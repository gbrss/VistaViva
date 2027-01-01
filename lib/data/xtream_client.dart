import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/media.dart';

class XtreamClient {
  XtreamClient(this.source);

  final PlaylistSource source;

  String get _base {
    var s = source.location.trim();
    if (!s.startsWith('http')) s = 'http://$s';
    return s.replaceAll(RegExp(r'/+$'), '');
  }

  String get _user => Uri.encodeComponent(source.username);
  String get _pass => Uri.encodeComponent(source.password);

  Future<dynamic> _get(String action, [String extra = '']) async {
    final uri = Uri.parse(
        '$_base/player_api.php?username=$_user&password=$_pass&action=$action$extra');
    final res = await http.get(uri).timeout(const Duration(seconds: 40));
    if (res.statusCode != 200) {
      throw Exception('El servidor respondió ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes, allowMalformed: true));
  }

  Future<List<MediaItem>> _section(
      String categories, String streams, MediaKind kind) async {
    final cats = await _get(categories);
    final list = await _get(streams);
    if (cats is! List || list is! List) {
      throw Exception('Revisa el servidor, usuario y contraseña');
    }
    final names = {
      for (final c in cats) '${c['category_id']}': '${c['category_name']}',
    };
    return [
      for (final s in list)
        () {
          final id = '${s['stream_id'] ?? s['series_id']}';
          final ext = '${s['container_extension'] ?? 'mp4'}';
          return MediaItem(
            id: '${kind.name}:$id',
            title: '${s['name'] ?? 'Sin título'}',
            kind: kind,
            logo: '${s['stream_icon'] ?? s['cover'] ?? ''}',
            group: names['${s['category_id']}'] ?? 'Sin categoría',
            seriesId: kind == MediaKind.series ? id : null,
            url: switch (kind) {
              MediaKind.live => '$_base/live/$_user/$_pass/$id.ts',
              MediaKind.movie => '$_base/movie/$_user/$_pass/$id.$ext',
              MediaKind.series => '',
            },
          );
        }(),
    ];
  }

  Future<List<MediaItem>> loadAll() async => [
        ...await _section(
            'get_live_categories', 'get_live_streams', MediaKind.live),
        ...await _section(
            'get_vod_categories', 'get_vod_streams', MediaKind.movie),
        ...await _section(
            'get_series_categories', 'get_series', MediaKind.series),
      ];

  Future<List<MediaItem>> episodes(MediaItem series) async {
    final data = await _get('get_series_info', '&series_id=${series.seriesId}');
    final seasons = data is Map ? data['episodes'] : null;
    final groups = seasons is Map
        ? seasons.values
        : seasons is List
            ? seasons
            : const [];
    return [
      for (final season in groups)
        for (final e in season as List)
          MediaItem(
            id: 'episode:${e['id']}',
            title: '${e['title'] ?? 'Capítulo ${e['episode_num']}'}',
            kind: MediaKind.series,
            logo: series.logo,
            group: 'Temporada ${e['season']}',
            url:
                '$_base/series/$_user/$_pass/${e['id']}.${e['container_extension'] ?? 'mp4'}',
          ),
    ];
  }
}
