import 'package:flutter_test/flutter_test.dart';
import 'package:vistaviva/data/m3u_parser.dart';
import 'package:vistaviva/models/media.dart';

void main() {
  test('lee atributos, títulos con comas y grupos', () {
    final items = parseM3u('''
#EXTM3U
#EXTINF:-1 tvg-logo="http://x/l.png" group-title="Noticias, Chile",Canal, Uno
http://x/canal.m3u8
#EXTINF:-1,Una película
#EXTGRP:Cine
http://x/peli.mp4
''');
    expect(items, hasLength(2));
    expect(items[0].title, 'Canal, Uno');
    expect(items[0].group, 'Noticias, Chile');
    expect(items[0].logo, 'http://x/l.png');
    expect(items[0].kind, MediaKind.live);
    expect(items[1].group, 'Cine');
    expect(items[1].kind, MediaKind.movie);
  });

  test('ignora URLs sueltas', () {
    expect(parseM3u('http://x/suelta.ts'), isEmpty);
  });
}
