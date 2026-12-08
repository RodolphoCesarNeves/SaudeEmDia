import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/domain/exam_result_record.dart';
import 'package:saude_em_dia/services/exam_result_repository.dart';

ExamResultRecord record({
  String id = 'exam-1',
  String specialty = 'Clínica Médica',
  String complaint = 'Check-up',
  String value = '90',
  DateTime? performedAt,
}) => ExamResultRecord(
  id: id,
  examType: 'Hemograma completo',
  performedAt: performedAt ?? DateTime(2025, 6, 10, 9),
  specialty: specialty,
  complaint: complaint,
  pdfPath: '',
  pdfFileName: '',
  extractedText: '',
  results: [ExamAnalyteResult(
    id: 'a1', name: 'Glicemia', value: value,
    unit: 'mg/dL', referenceRange: '70-99',
  )],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('saves and restores history records', () async {
    final repository = ExamResultRepository();
    await repository.save([record()]);
    final restored = await repository.load();
    expect(restored, hasLength(1));
    expect(restored.single.performedAt.year, 2025);
    expect(restored.single.results.single.value, '90');
  });

  test('supports insert, update and delete by record id', () async {
    final repository = ExamResultRepository();
    await repository.upsert(record());
    expect(await repository.load(), hasLength(1));

    await repository.upsert(record(specialty: 'Endocrinologia',
        complaint: 'Acompanhamento', value: '105'));
    final updated = await repository.load();
    expect(updated, hasLength(1));
    expect(updated.single.specialty, 'Endocrinologia');
    expect(updated.single.complaint, 'Acompanhamento');
    expect(updated.single.results.single.value, '105');

    await repository.delete('exam-1');
    expect(await repository.load(), isEmpty);
  });

  test('sorts records newest first', () async {
    final repository = ExamResultRepository();
    final older = record(id: 'older');
    await repository.save([older, record(id: 'newest', performedAt: DateTime(2026, 1, 1))]);
    final loaded = await repository.load();
    expect(loaded.first.id, 'newest');
  });

  test('returns an empty list for corrupted local storage', () async {
    SharedPreferences.setMockInitialValues({
      ExamResultRepository.storageKey: '{invalid json',
    });
    expect(await ExamResultRepository().load(), isEmpty);
  });
}
