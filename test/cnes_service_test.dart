import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:saude_em_dia/services/cnes_service.dart';

Map<String, dynamic> municipality({
  String name = 'Sumé',
  String uf = 'PB',
  String id = '2516300',
}) =>
    {
      'id': id,
      'nome': name,
      'microrregiao': {
        'mesorregiao': {
          'UF': {'sigla': uf},
        },
      },
    };

void main() {
  group('CnesService', () {
    test('resolve município pelo nome e UF sem depender de filtro não documentado',
        () async {
      final client = MockClient((request) async {
        if (request.url.host == 'servicodados.ibge.gov.br') {
          expect(request.url.path, '/api/v1/localidades/estados/PB/municipios');
          expect(request.url.queryParameters, isEmpty);
          return http.Response(
            jsonEncode([
              municipality(name: 'Sumé', uf: 'PE', id: '2600001'),
              municipality(),
            ]),
            200,
          );
        }
        expect(request.url.queryParameters['codigo_municipio'], '2516300');
        return http.Response(
          jsonEncode({
            'estabelecimentos': [
              {
                'CO_CNES': '123',
                'NO_FANTASIA': 'Hospital Municipal',
                'NO_MUNICIPIO': 'Sumé',
                'SG_UF': 'PB',
              },
              {
                'CO_CNES': '456',
                'NO_FANTASIA': 'Unidade Básica de Saúde',
                'NO_MUNICIPIO': 'Sumé',
                'SG_UF': 'PB',
              },
            ],
          }),
          200,
        );
      });

      final results = await http.runWithClient(
        () => CnesService().search(city: 'Sume', uf: 'PB', term: 'hospital'),
        () => client,
      );

      expect(results, hasLength(1));
      expect(results.single.cnes, '123');
      expect(results.single.name, 'Hospital Municipal');
    });

    test('rejeita UF inválida antes de consultar os serviços', () async {
      final client = MockClient((request) async {
        fail('Nenhuma requisição deve ser enviada para uma UF inválida.');
      });

      await expectLater(
        http.runWithClient(
          () => CnesService().search(city: 'Sumé', uf: 'Paraíba'),
          () => client,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('não aceita município com UF divergente', () async {
      final client = MockClient((request) async => http.Response(
            jsonEncode([municipality(uf: 'PE')]),
            200,
          ));

      await expectLater(
        http.runWithClient(
          () => CnesService().search(city: 'Sumé', uf: 'PB'),
          () => client,
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('informa quando o endpoint CNES exige autorização', () async {
      final client = MockClient((request) async {
        if (request.url.host == 'servicodados.ibge.gov.br') {
          return http.Response(jsonEncode([municipality()]), 200);
        }
        return http.Response('Unauthorized', 401);
      });

      await expectLater(
        http.runWithClient(
          () => CnesService().search(city: 'Sumé', uf: 'PB'),
          () => client,
        ),
        throwsA(
          predicate(
            (error) => error.toString().contains('exige autorização'),
          ),
        ),
      );
    });

    test('rejeita formato desconhecido da resposta CNES', () async {
      final client = MockClient((request) async {
        if (request.url.host == 'servicodados.ibge.gov.br') {
          return http.Response(jsonEncode([municipality()]), 200);
        }
        return http.Response(jsonEncode({'unexpected': []}), 200);
      });

      await expectLater(
        http.runWithClient(
          () => CnesService().search(city: 'Sumé', uf: 'PB'),
          () => client,
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('inclui o status HTTP real quando o IBGE está indisponível', () async {
      final client = MockClient(
        (request) async => http.Response('Service unavailable', 503),
      );

      await expectLater(
        http.runWithClient(
          () => CnesService().search(city: 'Sumé', uf: 'PB'),
          () => client,
        ),
        throwsA(
          predicate(
            (error) =>
                error.toString().contains('HTTP 503') &&
                !error.toString().contains(r'${response.statusCode}'),
          ),
        ),
      );
    });
  });
}
