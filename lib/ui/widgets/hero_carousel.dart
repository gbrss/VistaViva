import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/media.dart';
import 'artwork.dart';
import 'focus_card.dart';

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key, required this.items, required this.onOpen});

  final List<MediaItem> items;
  final ValueChanged<MediaItem> onOpen;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (widget.items.length > 1) setState(() => _index++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index % widget.items.length];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.34,
      child: FocusCard(
        autofocus: true,
        zoom: 1.01,
        onTap: () => widget.onOpen(item),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 900),
          child: Stack(key: ValueKey(item.id), fit: StackFit.expand, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 1.12),
              duration: const Duration(seconds: 7),
              builder: (_, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Artwork(item),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.group.toUpperCase(),
                      style: Theme.of(context).textTheme.labelMedium),
                  Text(item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
