import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/health_provider.dart';

/// Consulta o catálogo aberto do CNES usando os códigos oficiais do IBGE.
/// O CNES identifica estabelecimentos cadastrados; não confirma convênios.
class CnesService {
  static const endpoint = 'https://apidadosabertos.saude.gov.br/cnes/estabelecimentos';
  static const ibgeEndpoint = 'https://servicodados.ibge.gov.br/api/v1/localidades/municipios';

  Future<int> _municipalityCode(String city, String uf) async {
    final uri = Uri.parse(ibgeEndpoint).replace(queryParameters: {
      'nome': city,
      'orderBy': 'nome',
    });
    final response = await http.get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Não foi possível localizar o código IBGE do município.');
    }
    final rows = jsonDecode(response.body);
    if (rows is! List) throw const FormatException('Resposta inválida do IBGE.');
    final normalizedCity = _normalize(city);
    for (final item in rows) {
      final row = Map<String, dynamic>.from(item as Map);
      final region = Map<String, dynamic>.from(row['microrregiao']?['mesorregiao']?['UF'] ?? row['regiao-imediata']?['regiao-intermediaria']?['UF'] ?? {});
      final state = (region['sigla'] ?? '').toString().toUpperCase();
      if (_normalize((row['nome'] ?? '').toString()) == normalizedCity && state == uf.toUpperCase()) {
        return int.parse(row['id'].toString());
      }
    }
    throw Exception('Município não encontrado no IBGE para a UF informada.');
  }

  String _normalize(String value) => value.toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a').replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i').replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u').replaceAll('ç', 'c').trim();

  Future<List<HealthProvider>> search({
    required String city, required String uf, String term = '',
  }) async {
    final code = await _municipalityCode(city, uf);
    final uri = Uri.parse(endpoint).replace(queryParameters: {
      'codigo_municipio': code.toString(),
      'limit': '20',
      'offset': '0',
    });
    final response = await http.get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 25));
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('A API do CNES recusou a consulta. Verifique a credencial de acesso configurada para o serviço.');
    }
    if (response.statusCode != 200) {
      throw Exception('CNES indisponível: HTTP ${response.statusCode}.');
    }
    final body = jsonDecode(response.body);
    final rows = body is List ? body : (body['estabelecimentos'] ?? body['results'] ?? body['data'] ?? body['items'] ?? []) as List;
    final query = _normalize(term);
    return rows.map((e) => HealthProvider.fromJson(Map<String, dynamic>.from(e)))
        .where((p) => p.name.trim().isNotEmpty && (query.isEmpty || _normalize(p.name).contains(query)))
        .toList();
  }
}
