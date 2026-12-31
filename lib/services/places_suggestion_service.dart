import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

/// Sugestões de locais via Nominatim/OSM. A seleção apenas preenche o endereço;
/// não presume vínculo, agenda ou aceitação de convênio.
class PlacesSuggestionService {
  static const _endpoint = 'https://nominatim.openstreetmap.org/search';

  Future<List<PlaceSuggestion>> suggest(String query, {String countryCode = 'br'}) async {
    final value = query.trim();
    if (value.length < 3) return const [];
    Position? position;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 4)),
        );
      }
    } catch (_) {
      // A pesquisa continua sem viés geográfico se GPS/permissão estiver indisponível.
    }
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
    final uri = Uri.parse(_endpoint).replace(queryParameters: params);
    final response = await http.get(uri, headers: {
      'Accept': 'application/json',
      'User-Agent': 'SaudeEmDia/0.3 (mobile health organizer)',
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
