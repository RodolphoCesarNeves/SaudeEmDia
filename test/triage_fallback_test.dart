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
}
