import 'package:flutter/material.dart';

import '../data/xtream_client.dart';
import '../models/media.dart';
import '../state/app_state.dart';
import 'player_screen.dart';

class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key, required this.state, required this.series});

  final AppState state;
  final MediaItem series;

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  late final Future<List<MediaItem>> _episodes =
      XtreamClient(widget.state.active).episodes(widget.series);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.series.title)),
        body: FutureBuilder(
          future: _episodes,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text('No se pudieron cargar los capítulos'));
            }
            final list = snapshot.data;
            if (list == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => ListTile(
                autofocus: i == 0,
                leading: const Icon(Icons.play_circle_outline_rounded),
                title: Text(list[i].title),
                subtitle: Text(list[i].group),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      PlayerScreen(state: widget.state, item: list[i]),
                )),
              ),
            );
          },
        ),
      );
}
