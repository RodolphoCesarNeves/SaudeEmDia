import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/features/home/home_page.dart';

void main() {
  final now = DateTime(2026, 12, 13, 9);

  test('compromisso preventivo agendado aparece uma única vez no resumo', () {
    final summary = buildUpcomingSummary(
      appointmentsJson: jsonEncode([
        {
          'id': 'appointment-1',
          'name': 'Consulta cardiológica',
          'type': 'Consulta',
          'date': '2026-12-20T14:30:00',
          'state': 'planned',
          'preventiveRecordId': 'preventive-1',
          'doctor': 'Dra. Ana',
        },
      ]),
      preventiveJson: jsonEncode([
        {
          'id': 'preventive-1',
          'title': 'Avaliação cardiológica',
          'category': 'Consulta',
          'dueDate': '2026-12-20T00:00:00',
          'status': 'pending',
        },
      ]),
      now: now,
    );

    expect(summary.items, hasLength(1));
    expect(summary.consultations, 1);
    expect(summary.exams, 0);
    expect(summary.vaccines, 0);
  });

  test('não inclui compromissos concluídos nem registros anteriores a hoje', () {
    final summary = buildUpcomingSummary(
      appointmentsJson: jsonEncode([
        {
          'name': 'Consulta concluída',
          'type': 'Consulta',
          'date': '2026-12-20',
          'state': 'completed',
        },
        {
          'name': 'Consulta passada',
          'type': 'Consulta',
          'date': '2026-12-12',
          'state': 'planned',
        },
      ]),
      preventiveJson: jsonEncode([
        {
          'id': 'exam-old',
          'title': 'Exame antigo',
          'category': 'Exame',
          'dueDate': '2026-12-01',
          'status': 'pending',
        },
        {
          'id': 'vaccine-done',
          'title': 'Vacina realizada',
          'category': 'Vacina',
          'dueDate': '2026-12-20',
          'status': 'completed',
        },
      ]),
      now: now,
    );

    expect(summary.items, isEmpty);
    expect(summary.consultations, 0);
    expect(summary.exams, 0);
    expect(summary.vaccines, 0);
  });

  test('JSON inválido ou com estrutura inesperada não derruba o resumo', () {
    final malformed = buildUpcomingSummary(
      appointmentsJson: '{json quebrado',
      preventiveJson: jsonEncode({'not': 'a list'}),
      now: now,
    );
    expect(malformed.items, isEmpty);

    final wrongEntryType = buildUpcomingSummary(
      appointmentsJson: jsonEncode([null, 'texto', 42]),
      preventiveJson: null,
      now: now,
    );
    expect(wrongEntryType.items, isEmpty);
  });

  test('contabiliza separadamente consultas, exames e vacinas futuras', () {
    final summary = buildUpcomingSummary(
      appointmentsJson: jsonEncode([
        {
          'name': 'Consulta clínica',
          'type': 'Consulta',
          'date': '2026-12-14',
          'state': 'planned',
        },
      ]),
      preventiveJson: jsonEncode([
        {
          'id': 'exam-1',
          'title': 'Hemograma',
          'category': 'Exame',
          'dueDate': '2026-12-15',
          'status': 'pending',
        },
        {
          'id': 'vaccine-1',
          'title': 'Revisão vacinal',
          'category': 'Vacina',
          'dueDate': '2026-12-16',
          'status': 'pending',
        },
      ]),
      now: now,
    );

    expect(summary.items, hasLength(3));
    expect(summary.consultations, 1);
    expect(summary.exams, 1);
    expect(summary.vaccines, 1);
  });
}
