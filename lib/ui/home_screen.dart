import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/media.dart';
import '../state/app_state.dart';
import 'player_screen.dart';
import 'series_screen.dart';
import 'sources_screen.dart';
import 'widgets/artwork.dart';
import 'widgets/aurora_background.dart';
import 'widgets/focus_card.dart';
import 'widgets/hero_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  MediaKind? _kind;
  bool _onlyFavorites = false;
  String? _group;
  String _query = '';

  AppState get state => widget.state;

  void _open(MediaItem item) {
    final isSeries = item.seriesId != null;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => isSeries
          ? SeriesScreen(state: state, series: item)
          : PlayerScreen(state: state, item: item),
    ));
  }

  void _filter(MediaKind? kind, {bool favorites = false}) => setState(() {
        _kind = kind;
        _onlyFavorites = favorites;
        _group = null;
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: ListenableBuilder(listenable: state, builder: _content),
          ),
        ),
      );

  Widget _content(BuildContext context, Widget? _) {
    final section = state.items.where((i) =>
        (_kind == null || i.kind == _kind) &&
        (!_onlyFavorites || state.isFavorite(i)));
    final groups = {for (final i in section) i.group}.toList()..sort();
    final query = _query.toLowerCase();
    final visible = section
        .where((i) =>
            (_group == null || i.group == _group) &&
            i.title.toLowerCase().contains(query))
        .toList();
    final resume = state.items.where((i) => state.positionOf(i) > 0).toList();
    final showHero = visible.isNotEmpty && query.isEmpty;

    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList.list(children: [
          Row(children: [
            ShaderMask(
              shaderCallback: Brand.gradient.createShader,
              child: const Text('VistaViva',
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white)),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Recargar',
              onPressed: state.load,
              icon: const Icon(Icons.refresh_rounded),
            ),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SourcesScreen(state: state))),
              icon: const Icon(Icons.playlist_add_rounded),
              label: const Text('Mis listas'),
            ),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ChoiceChip(
              label: const Text('Inicio'),
              selected: _kind == null && !_onlyFavorites,
              onSelected: (_) => _filter(null),
            ),
            for (final k in MediaKind.values)
              ChoiceChip(
                label: Text(k.label),
                selected: _kind == k,
                onSelected: (_) => _filter(k),
              ),
            ChoiceChip(
              label: const Text('Mi lista'),
              selected: _onlyFavorites,
              onSelected: (_) => _filter(null, favorites: true),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Buscar',
              filled: true,
              border: OutlineInputBorder(),
            ),
          ),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(state.error!)),
            ),
          if (showHero) ...[
            const SizedBox(height: 16),
            HeroCarousel(
              key: ValueKey('${state.active.id}$_kind$_group$_onlyFavorites'),
              items: visible.take(6).toList(),
              onOpen: _open,
            ),
          ],
          if (resume.isNotEmpty && _kind == null && query.isEmpty) ...[
            const SizedBox(height: 20),
            Text('Seguir viendo',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(8),
                itemCount: resume.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) =>
                    SizedBox(width: 190, child: _card(resume[i])),
              ),
            ),
          ],
          if (groups.length > 1) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final g in [null, ...groups])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(g ?? 'Todas'),
                      selected: _group == g,
                      onSelected: (_) => setState(() => _group = g),
                    ),
                  ),
              ]),
            ),
          ],
        ]),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            childAspectRatio: 1.15,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemCount: visible.length,
          itemBuilder: (_, i) => _card(visible[i]),
        ),
      ),
    ]);
  }

  Widget _card(MediaItem item) => FocusCard(
        onTap: () => _open(item),
        onLongPress: () => state.toggleFavorite(item),
        child: Stack(fit: StackFit.expand, children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: Artwork(item)),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(item.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          if (state.isFavorite(item))
            const Positioned(
              top: 8,
              right: 8,
              child: Icon(Icons.favorite_rounded, color: Brand.coral),
            ),
        ]),
      );
}
