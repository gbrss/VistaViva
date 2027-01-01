import '../models/media.dart';

final _attribute = RegExp(r'([\w-]+)="([^"]*)"');
final _videoFile =
    RegExp(r'\.(mp4|mkv|avi|mov|webm)(\?.*)?$', caseSensitive: false);

/// Posición de la coma que separa los atributos del título (fuera de comillas).
int _titleComma(String line) {
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    if (line[i] == '"') quoted = !quoted;
    if (line[i] == ',' && !quoted) return i;
  }
  return -1;
}

List<MediaItem> parseM3u(String text) {
  final items = <MediaItem>[];
  String? info;
  String? group;
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#EXTINF')) {
      info = line;
    } else if (line.startsWith('#EXTGRP:')) {
      group = line.substring(8).trim();
    } else if (line.isNotEmpty && !line.startsWith('#') && info != null) {
      final comma = _titleComma(info);
      final head = comma < 0 ? info : info.substring(0, comma);
      final attrs = {
        for (final m in _attribute.allMatches(head)) m[1]!.toLowerCase(): m[2]!,
      };
      var title = comma < 0 ? '' : info.substring(comma + 1).trim();
      if (title.isEmpty) title = attrs['tvg-name'] ?? 'Sin título';
      final category = attrs['group-title'] ?? group ?? '';
      final isVod = _videoFile.hasMatch(line) || line.contains('/movie/');
      items.add(MediaItem(
        id: line,
        title: title,
        url: line,
        logo: attrs['tvg-logo'] ?? '',
        group: category.isEmpty ? 'Sin categoría' : category,
        kind: line.contains('/series/')
            ? MediaKind.series
            : isVod
                ? MediaKind.movie
                : MediaKind.live,
      ));
      info = null;
      group = null;
    }
  }
  return items;
}
