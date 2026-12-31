import 'dart:convert';
import 'package:http/http.dart' as http;
import '../domain/health_provider.dart';

/// Consulta o catálogo do CNES usando códigos oficiais de municípios do IBGE.
/// O CNES identifica estabelecimentos; não confirma convênios.
class CnesService {
  static const endpoint =
      'https://apidadosabertos.saude.gov.br/cnes/estabelecimentos';
  static const ibgeEndpoint =
      'https://servicodados.ibge.gov.br/api/v1/localidades/estados';

  Future<int> _municipalityCode(String city, String uf) async {
    final normalizedUf = uf.trim().toUpperCase();
    if (!RegExp(r'^[A-Z]{2}
    final response = await http
        .get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception(
        'Não foi possível localizar o código IBGE do município (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Resposta inválida do serviço de localidades do IBGE.');
    }

    final normalizedCity = _normalize(city);
    for (final item in decoded) {
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final microUf = row['microrregiao'] is Map
          ? (row['microrregiao'] as Map)['mesorregiao'] is Map
              ? ((row['microrregiao'] as Map)['mesorregiao'] as Map)['UF']
              : null
          : null;
      final immediateUf = row['regiao-imediata'] is Map
          ? (row['regiao-imediata'] as Map)['regiao-intermediaria'] is Map
              ? ((row['regiao-imediata'] as Map)['regiao-intermediaria']
                  as Map)['UF']
              : null
          : null;
      final region = microUf ?? immediateUf;
      final state = region is Map
          ? (region['sigla'] ?? '').toString().toUpperCase()
          : '';
      if (_normalize((row['nome'] ?? '').toString()) == normalizedCity &&
          state == normalizedUf) {
        final id = int.tryParse((row['id'] ?? '').toString());
        if (id != null) return id;
      }
    }
    throw Exception('Município não encontrado no IBGE para a UF informada.');
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll('ç', 'c')
      .trim();

  List<dynamic> _extractRows(dynamic body) {
    if (body is List) return body;
    if (body is Map) {
      for (final key in const [
        'estabelecimentos',
        'results',
        'data',
        'items',
      ]) {
        final value = body[key];
        if (value is List) return value;
      }
    }
    throw const FormatException(
      'Formato de resposta do CNES não reconhecido. Nenhum resultado foi exibido.',
    );
  }

  Future<List<HealthProvider>> search({
    required String city,
    required String uf,
    String term = '',
  }) async {
    final code = await _municipalityCode(city, uf);
    final uri = Uri.parse(endpoint).replace(queryParameters: {
      'codigo_municipio': code.toString(),
      'limit': '20',
      'offset': '0',
    });
    final response = await http
        .get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception(
        'A API do CNES exige autorização para esta consulta (HTTP ${response.statusCode}).',
      );
    }
    if (response.statusCode != 200) {
      throw Exception('CNES indisponível: HTTP ${response.statusCode}.');
    }

    final body = jsonDecode(response.body);
    final rows = _extractRows(body);
    final query = _normalize(term);
    return rows
        .whereType<Map>()
        .map((row) => HealthProvider.fromJson(
              Map<String, dynamic>.from(row),
            ))
        .where((provider) =>
            provider.name.trim().isNotEmpty &&
            (query.isEmpty || _normalize(provider.name).contains(query)))
        .toList();
  }
}
).hasMatch(normalizedUf)) {
      throw const FormatException('Informe uma UF válida com duas letras.');
    }
    // Consulta somente os municípios da UF informada, em vez de baixar a
    // relação nacional completa a cada busca por estabelecimento.
    final uri = Uri.parse('$ibgeEndpoint/$normalizedUf/municipios');
    final response = await http
        .get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception(
        'Não foi possível localizar o código IBGE do município (HTTP ${response.statusCode}).',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Resposta inválida do serviço de localidades do IBGE.');
    }

    final normalizedCity = _normalize(city);
    final normalizedUf = uf.trim().toUpperCase();
    for (final item in decoded) {
      if (item is! Map) continue;
      final row = Map<String, dynamic>.from(item);
      final microUf = row['microrregiao'] is Map
          ? (row['microrregiao'] as Map)['mesorregiao'] is Map
              ? ((row['microrregiao'] as Map)['mesorregiao'] as Map)['UF']
              : null
          : null;
      final immediateUf = row['regiao-imediata'] is Map
          ? (row['regiao-imediata'] as Map)['regiao-intermediaria'] is Map
              ? ((row['regiao-imediata'] as Map)['regiao-intermediaria']
                  as Map)['UF']
              : null
          : null;
      final region = microUf ?? immediateUf;
      final state = region is Map
          ? (region['sigla'] ?? '').toString().toUpperCase()
          : '';
      if (_normalize((row['nome'] ?? '').toString()) == normalizedCity &&
          state == normalizedUf) {
        final id = int.tryParse((row['id'] ?? '').toString());
        if (id != null) return id;
      }
    }
    throw Exception('Município não encontrado no IBGE para a UF informada.');
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[áàâãä]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[íìîï]'), 'i')
      .replaceAll(RegExp(r'[óòôõö]'), 'o')
      .replaceAll(RegExp(r'[úùûü]'), 'u')
      .replaceAll('ç', 'c')
      .trim();

  List<dynamic> _extractRows(dynamic body) {
    if (body is List) return body;
    if (body is Map) {
      for (final key in const [
        'estabelecimentos',
        'results',
        'data',
        'items',
      ]) {
        final value = body[key];
        if (value is List) return value;
      }
    }
    throw const FormatException(
      'Formato de resposta do CNES não reconhecido. Nenhum resultado foi exibido.',
    );
  }

  Future<List<HealthProvider>> search({
    required String city,
    required String uf,
    String term = '',
  }) async {
    final code = await _municipalityCode(city, uf);
    final uri = Uri.parse(endpoint).replace(queryParameters: {
      'codigo_municipio': code.toString(),
      'limit': '20',
      'offset': '0',
    });
    final response = await http
        .get(uri, headers: {'accept': 'application/json'})
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception(
        'A API do CNES exige autorização para esta consulta (HTTP ${response.statusCode}).',
      );
    }
    if (response.statusCode != 200) {
      throw Exception('CNES indisponível: HTTP ${response.statusCode}.');
    }

    final body = jsonDecode(response.body);
    final rows = _extractRows(body);
    final query = _normalize(term);
    return rows
        .whereType<Map>()
        .map((row) => HealthProvider.fromJson(
              Map<String, dynamic>.from(row),
            ))
        .where((provider) =>
            provider.name.trim().isNotEmpty &&
            (query.isEmpty || _normalize(provider.name).contains(query)))
        .toList();
  }
}
