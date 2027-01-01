import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/media.dart';

/// Las listas (con sus credenciales) van cifradas; el resto en preferencias.
class Store {
  static const _secure = FlutterSecureStorage();

  Future<List<PlaylistSource>> sources() async {
    final raw = await _secure.read(key: 'sources');
    if (raw == null) return [];
    return [
      for (final j in jsonDecode(raw) as List)
        PlaylistSource.fromJson(j as Map<String, dynamic>),
    ];
  }

  Future<void> saveSources(List<PlaylistSource> list) => _secure.write(
      key: 'sources', value: jsonEncode([for (final s in list) s.toJson()]));

  Future<String?> activeSource() async =>
      (await SharedPreferences.getInstance()).getString('active');

  Future<void> saveActiveSource(String id) async =>
      (await SharedPreferences.getInstance()).setString('active', id);

  Future<Set<String>> favorites() async =>
      ((await SharedPreferences.getInstance()).getStringList('favorites') ?? [])
          .toSet();

  Future<void> saveFavorites(Set<String> ids) async =>
      (await SharedPreferences.getInstance())
          .setStringList('favorites', ids.toList());

  /// Posiciones en segundos para "Seguir viendo".
  Future<Map<String, int>> positions() async {
    final raw =
        (await SharedPreferences.getInstance()).getString('positions') ?? '{}';
    return Map<String, int>.from(jsonDecode(raw) as Map);
  }

  Future<void> savePositions(Map<String, int> p) async =>
      (await SharedPreferences.getInstance())
          .setString('positions', jsonEncode(p));
}
