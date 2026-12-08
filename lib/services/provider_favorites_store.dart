import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/health_provider.dart';

/// Mantém favoritos separados dos dados originais retornados pelo CNES.
class ProviderFavoritesStore {
  static const storageKey = 'provider_favorites_v1';

  String idFor(HealthProvider provider) {
    final cnes = provider.cnes.trim();
    if (cnes.isNotEmpty) return 'CNES:$cnes';
    return 'MANUAL:${provider.name.trim().toLowerCase()}|${provider.city.trim().toLowerCase()}|${provider.uf.trim().toLowerCase()}';
  }

  Future<List<HealthProvider>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((item) => HealthProvider.fromJson(
              Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> contains(HealthProvider provider) async {
    final id = idFor(provider);
    final favorites = await load();
    return favorites.any((item) => idFor(item) == id);
  }

  Future<bool> toggle(HealthProvider provider) async {
    final favorites = await load();
    final id = idFor(provider);
    final exists = favorites.any((item) => idFor(item) == id);
    if (exists) {
      favorites.removeWhere((item) => idFor(item) == id);
    } else {
      favorites.add(provider);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
    return !exists;
  }

  Future<void> remove(HealthProvider provider) async {
    final favorites = await load();
    final id = idFor(provider);
    favorites.removeWhere((item) => idFor(item) == id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(favorites.map((item) => item.toJson()).toList()),
    );
  }
}
