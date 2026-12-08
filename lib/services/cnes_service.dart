import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/health_provider.dart';

/// Fonte oficial aberta CNES. O endpoint deve ser confirmado e homologado
/// contra o catálogo atual do Dados Abertos do SUS antes de produção.
class CnesService {
  static const endpoint = 'https://apidadosabertos.saude.gov.br/cnes/estabelecimentos';
  Future<List<HealthProvider>> search({required String city, required String uf, String term = ''}) async {
    final uri = Uri.parse(endpoint).replace(queryParameters: {'limit': '100', 'offset': '0', 'municipio': city, 'uf': uf});
    final response = await http.get(uri, headers: {'accept': 'application/json'}).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('CNES indisponível: HTTP ${response.statusCode}');
    final body = jsonDecode(response.body);
    final rows = body is List ? body : (body['estabelecimentos'] ?? body['results'] ?? body['data'] ?? []) as List;
    return rows.map((e) => HealthProvider.fromJson(Map<String, dynamic>.from(e))).where((p) => term.isEmpty || p.name.toLowerCase().contains(term.toLowerCase())).toList();
  }
}
