enum MediaKind { live, movie, series }

extension MediaKindLabel on MediaKind {
  String get label => switch (this) {
        MediaKind.live => 'En vivo',
        MediaKind.movie => 'Películas',
        MediaKind.series => 'Series',
      };
}

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.kind,
    this.url = '',
    this.logo = '',
    this.group = 'Sin categoría',
    this.seriesId,
  });

  final String id;
  final String title;
  final MediaKind kind;

  /// Vacío en las series de Xtream: sus capítulos se piden al abrirlas.
  final String url;
  final String logo;
  final String group;
  final String? seriesId;
}

enum SourceType { demo, m3uUrl, m3uFile, xtream }

class PlaylistSource {
  const PlaylistSource({
    required this.id,
    required this.name,
    required this.type,
    this.location = '',
    this.username = '',
    this.password = '',
  });

  final String id;
  final String name;
  final SourceType type;

  /// URL o ruta de la lista, o dirección del servidor Xtream.
  final String location;
  final String username;
  final String password;

  static const demo = PlaylistSource(
    id: 'demo',
    name: 'Muestra libre',
    type: SourceType.demo,
  );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'location': location,
        'username': username,
        'password': password,
      };

  factory PlaylistSource.fromJson(Map<String, dynamic> j) => PlaylistSource(
        id: j['id'] as String,
        name: j['name'] as String,
        type: SourceType.values.byName(j['type'] as String),
        location: j['location'] as String? ?? '',
        username: j['username'] as String? ?? '',
        password: j['password'] as String? ?? '',
      );
}
