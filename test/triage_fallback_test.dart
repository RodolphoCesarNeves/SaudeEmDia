import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/services/triage/triage_provider.dart';

void main() {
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
