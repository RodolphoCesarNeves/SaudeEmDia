import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/domain/preventive_record.dart';

void main() {
  PreventiveRecord record({int interval = 0, String unit = 'meses'}) =>
      PreventiveRecord(
        id: 'manual-1',
        title: 'Hemograma',
        category: 'Exame',
        guidance: 'Conforme orientação profissional',
        source: 'Registro pessoal',
        year: 2027,
        dueDate: DateTime(2027, 1, 31, 9),
        generated: false,
        repeatInterval: interval,
        repeatUnit: unit,
      );

  test('persists recurrence settings and restores legacy records without recurrence', () {
    final recurring = PreventiveRecord.fromJson(record(interval: 2).toJson());
    expect(recurring.repeatInterval, 2);
    expect(recurring.repeatUnit, 'meses');

    final legacyJson = record().toJson()
      ..remove('repeatInterval')
      ..remove('repeatUnit');
    final legacy = PreventiveRecord.fromJson(legacyJson);
    expect(legacy.repeatInterval, 0);
    expect(legacy.repeatUnit, 'meses');
  });

  test('copyWith preserves recurrence unless explicitly changed', () {
    final original = record(interval: 3, unit: 'anos');
    final updated = original.copyWith(title: 'Consulta');
    expect(updated.title, 'Consulta');
    expect(updated.repeatInterval, 3);
    expect(updated.repeatUnit, 'anos');

    final disabled = updated.copyWith(repeatInterval: 0);
    expect(disabled.repeatInterval, 0);
  });
}
