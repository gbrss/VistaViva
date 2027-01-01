import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/media.dart';

/// Imagen del contenido; si no tiene o falla, una carátula generada.
class Artwork extends StatelessWidget {
  const Artwork(this.item, {super.key});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final hue = (item.title.hashCode % 360).abs().toDouble();
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, hue, 0.6, 0.42).toColor(),
            Brand.panel,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          item.kind == MediaKind.live
              ? Icons.live_tv_rounded
              : Icons.movie_rounded,
          size: 48,
          color: Colors.white70,
        ),
      ),
    );
    if (item.logo.isEmpty) return fallback;
    return Image.network(
      item.logo,
      fit: item.kind == MediaKind.live ? BoxFit.contain : BoxFit.cover,
      cacheWidth: 480,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
