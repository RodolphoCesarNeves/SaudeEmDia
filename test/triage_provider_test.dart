import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saude_em_dia/services/triage/triage_models.dart';
import 'package:saude_em_dia/services/triage/triage_provider.dart';

void main() {
  group('BackendTriageProvider contract', () {
    test('sends only the supported triage fields and parses Gemini response', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode({
            'provider': 'gemini',
            'result': {
              'resumo_simples': 'Resposta sintética de integração.',
              'exames_analise': {
                'tipo_exame': 'Hemograma',
                'achados_alterados': ['Achado fictício'],
                'observacoes': 'Observação sintética',
              },
              'imagem_analise': {
                'caracteristicas_visuais': <String>[],
                'qualidade_foto_suficiente': false,
              },
              'hipoteses_diferenciais': [
                {
                  'condicao': 'Possibilidade fictícia',
                  'compatibilidade': 'moderada',
                  'justificativa': 'Dado sintético para teste',
                },
              ],
              'sinais_de_alerta_urgencia': <String>[],
              'especialidade_recomendada': 'Clínica médica',
              'aviso_legal': 'Não é diagnóstico.',
            },
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final provider = BackendTriageProvider(client: client);
      final response = await provider.analyze(const TriageRequest(
        symptoms: 'Sintoma fictício',
        examType: 'Hemograma',
        examText: 'Laudo sintético',
        medicationQuestion: 'Pergunta sintética',
        evolutionHours: 12,
        painScore: 2,
        fever: false,
      ));

      expect(captured.method, 'POST');
      expect(captured.url.path, '/v1/triage');
      final sent = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(sent, {
        'symptoms': 'Sintoma fictício',
        'examType': 'Hemograma',
        'examText': 'Laudo sintético',
        'medicationQuestion': 'Pergunta sintética',
        'evolutionHours': 12,
        'painScore': 2,
        'fever': false,
      });
      expect(sent.containsKey('imagePath'), isFalse);
      expect(response.provider, 'gemini');
      final result = TriageResult.fromJson(response.json);
      expect(result.summary, 'Resposta sintética de integração.');
      expect(result.examType, 'Hemograma');
      expect(result.alteredFindings, ['Achado fictício']);
      expect(result.hypotheses.single.compatibility, TriageCompatibility.moderate);
      expect(result.legalNotice, 'Não é diagnóstico.');
    });

    test('surfaces non-200 backend status without parsing an invalid body', () async {
      final provider = BackendTriageProvider(
        client: MockClient((_) async => http.Response('{"error":"all_providers_unavailable"}', 502)),
      );
      await expectLater(
        provider.analyze(const TriageRequest(symptoms: 'Sintoma fictício')),
        throwsA(isA<TriageProviderException>().having(
          (error) => error.message,
          'message',
          contains('HTTP 502'),
        )),
      );
    });

    test('rejects a successful HTTP response without a result object', () async {
      final provider = BackendTriageProvider(
        client: MockClient((_) async => http.Response(
          '{"provider":"gemini","result":null}',
          200,
          headers: {'content-type': 'application/json'},
        )),
      );
      await expectLater(
        provider.analyze(const TriageRequest(symptoms: 'Sintoma fictício')),
        throwsA(isA<TriageProviderException>().having(
          (error) => error.message,
          'message',
          contains('Resposta de triagem ausente'),
        )),
      );
    });
  });
}
