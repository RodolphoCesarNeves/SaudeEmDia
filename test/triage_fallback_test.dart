import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saude_em_dia/services/triage/triage_provider.dart';

void main() {

  test('backend provider parses the server-selected AI provider and triage result', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/v1/triage');
      expect(request.headers['content-type'], contains('application/json'));
      expect(request.body, contains('tosse leve'));
      return http.Response(
        '{"provider":"huggingface","result":{"resumo_simples":"Resposta informativa","exames_analise":{"tipo_exame":"","achados_alterados":[],"observacoes":""},"imagem_analise":{"caracteristicas_visuais":[],"qualidade_foto_suficiente":false},"hipoteses_diferenciais":[],"sinais_de_alerta_urgencia":[],"especialidade_recomendada":"","aviso_legal":"Não é diagnóstico."}}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final provider = BackendTriageProvider(client: client);
    final response = await provider.analyze(const TriageRequest(symptoms: 'tosse leve'));

    expect(response.provider, 'huggingface');
    expect(response.json['resumo_simples'], 'Resposta informativa');
    client.close();
  });

  test('backend provider rejects server errors without exposing credentials', () async {
    final client = MockClient((_) async => http.Response('{"error":"all_providers_unavailable"}', 502));
    final provider = BackendTriageProvider(client: client);

    expect(
      () => provider.analyze(const TriageRequest(symptoms: 'tosse leve')),
      throwsA(isA<TriageProviderException>()),
    );
    client.close();
  });

  test('local fallback flags emergency wording without inventing a diagnosis', () {
    final service = TriageService(providers: const []);
    return service.analyze(const TriageRequest(
      symptoms: 'Estou com dor no peito',
    )).then((result) {
      expect(result.provider, 'Fallback Local');
      expect(result.result.urgentWarningSigns, isNotEmpty);
      expect(result.result.hypotheses, isEmpty);
      expect(result.result.legalNotice, contains('não é diagnóstico'));
    });
  });

  test('local fallback returns limitations for non-alert symptoms', () async {
    final service = TriageService(providers: const []);
    final result = await service.analyze(const TriageRequest(
      symptoms: 'tosse leve há dois dias',
    ));

    expect(result.provider, 'Fallback Local');
    expect(result.result.urgentWarningSigns, isEmpty);
    expect(result.result.summary, contains('não é possível avaliar'));
  });
  test('limits a failing provider to one retry before local fallback', () async {
    final provider = _AlwaysUnavailableProvider();
    final service = TriageService(providers: [provider]);

    final result = await service.analyze(const TriageRequest(
      symptoms: 'tosse leve',
    ));

    expect(provider.attempts, 2);
    expect(result.provider, 'Fallback Local');
    expect(result.fallbackReason, 'provedor indisponível ou resposta inválida');
  });
}

class _AlwaysUnavailableProvider implements TriageProvider {
  int attempts = 0;

  @override
  String get name => 'Fake unavailable';

  @override
  Future<TriageProviderResponse> analyze(TriageRequest request) async {
    attempts++;
    throw const TriageProviderException('HTTP 503');
  }
}
