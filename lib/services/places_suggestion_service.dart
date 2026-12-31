import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

/// Sugestões de locais via Nominatim/OSM. A seleção apenas preenche o endereço.
class PlacesSuggestionService {
  static const _endpoint = 'https://nominatim.openstreetmap.org/search';
  static Position? _cachedPosition;
  static DateTime? _positionCachedAt;
  static DateTime? _lastRequestAt;
  static Future<void> _requestQueue = Future<void>.value();

  Future<void> _respectRateLimit() {
    final done = Completer<void>();
    final previous = _requestQueue;
    _requestQueue = done.future;
    return previous.then((_) async {
      final last = _lastRequestAt;
      if (last != null) {
        final remaining = const Duration(milliseconds: 1100) -
            DateTime.now().difference(last);
        if (remaining > Duration.zero) await Future<void>.delayed(remaining);
      }
      _lastRequestAt = DateTime.now();
      done.complete();
    });
  }

  Future<Position?> _getCachedPosition() async {
    final cachedAt = _positionCachedAt;
    if (_cachedPosition != null && cachedAt != null &&
        DateTime.now().difference(cachedAt) < const Duration(minutes: 10)) {
      return _cachedPosition;
    }
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        _cachedPosition = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 4),
          ),
        );
        _positionCachedAt = DateTime.now();
      }
    } catch (_) {
      // A busca textual continua mesmo sem GPS ou permissão de localização.
    }
    return _cachedPosition;
  }

  Future<List<PlaceSuggestion>> suggest(String query, {String countryCode = 'br'}) async {
    final value = query.trim();
    if (value.length < 3) return const [];
    final position = await _getCachedPosition();
    final params = <String, String>{
      'q': value,
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '7',
      'countrycodes': countryCode,
    };
    if (position != null) {
      const span = 0.12;
      params['viewbox'] = '${position.longitude - span},${position.latitude + span},${position.longitude + span},${position.latitude - span}';
    }
    await _respectRateLimit();
    final uri = Uri.parse(_endpoint).replace(queryParameters: params);
    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
      'User-Agent': 'SaudeEmDia/0.3',
    }).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Serviço de locais indisponível (HTTP ${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) throw const FormatException('Resposta de locais inválida.');
    return decoded.whereType<Map>().map((item) {
      final row = Map<String, dynamic>.from(item);
      return PlaceSuggestion(
        name: (row['name'] ?? '').toString(),
        displayName: (row['display_name'] ?? '').toString(),
        latitude: (row['lat'] ?? '').toString(),
        longitude: (row['lon'] ?? '').toString(),
      );
    }).where((place) => place.displayName.isNotEmpty).toList();
  }
}

class PlaceSuggestion {
  final String name;
  final String displayName;
  final String latitude;
  final String longitude;
  const PlaceSuggestion({
    required this.name,
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });
}
