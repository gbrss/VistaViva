import 'dart:async';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../models/media.dart';
import '../state/app_state.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.state, required this.item});

  final AppState state;
  final MediaItem item;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final _player = Player();
  late final _video = VideoController(_player);
  final _subscriptions = <StreamSubscription<dynamic>>[];
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    var resume = widget.state.positionOf(widget.item);
    _subscriptions.addAll([
      _player.stream.position.listen((p) => _position = p),
      _player.stream.duration.listen((d) {
        _duration = d;
        if (resume > 0 && d > Duration.zero) {
          _player.seek(Duration(seconds: resume));
          resume = 0;
        }
      }),
      _player.stream.error.listen((_) {
        if (mounted) setState(() => _failed = true);
      }),
    ]);
    _player.open(Media(widget.item.url));
  }

  @override
  void dispose() {
    final position = _position;
    final duration = _duration;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    // Después del cierre: guardar avisa a la portada y no puede hacerse aquí.
    Future.microtask(
        () => widget.state.savePosition(widget.item, position, duration));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(widget.item.title),
          backgroundColor: Colors.black,
          actions: [
            ListenableBuilder(
              listenable: widget.state,
              builder: (_, __) => IconButton(
                tooltip: 'Mi lista',
                onPressed: () => widget.state.toggleFavorite(widget.item),
                icon: Icon(widget.state.isFavorite(widget.item)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded),
              ),
            ),
          ],
        ),
        body: Column(children: [
          if (_failed)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('Hay un problema al reproducir este contenido'),
            ),
          Expanded(child: Video(controller: _video)),
        ]),
      );
}
