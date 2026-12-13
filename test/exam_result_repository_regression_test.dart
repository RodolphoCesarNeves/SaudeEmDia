import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/services/exam_result_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('mantém exames válidos quando um registro do backup está malformado', () async {
    SharedPreferences.setMockInitialValues({
      ExamResultRepository.storageKey: jsonEncode([
        {
          'id': 'exam-valid',
          'examType': 'Hemograma completo',
          'performedAt': '2026-10-10T08:00:00.000',
          'results': [
            {'id': 'h1', 'name': 'Hemoglobina', 'value': '14', 'unit': 'g/dL', 'referenceRange': ''}
          ],
        },
        {
          'id': 'exam-invalid',
          'examType': 'Registro antigo',
          'performedAt': '2026-10-11T08:00:00.000',
          'results': 'estrutura incompatível',
        },
      ]),
    });
    final records = await ExamResultRepository().load();
    expect(records, hasLength(1));
    expect(records.single.id, 'exam-valid');
    expect(records.single.results.single.value, '14');
  });
}
