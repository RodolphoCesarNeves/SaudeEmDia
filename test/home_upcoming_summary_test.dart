import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/features/home/home_page.dart';

void main() {
  group('buildUpcomingSummary', () {
    final today = DateTime(2026, 12, 9, 10);

    test('não duplica prevenção já vinculada a compromisso agendado', () {
      final summary = buildUpcomingSummary(
        now: today,
        appointmentsJson: jsonEncode([
          {
            'id': 'appointment-1',
            'preventiveRecordId': 'exam-1',
            'name': 'Hemograma',
            'type': 'Exame',
            'date': '2026-12-15T08:30:00',
            'state': 'planned',
          }
        ]),
        preventiveJson: jsonEncode([
          {
            'id': 'exam-1',
            'title': 'Hemograma',
            'category': 'Exame',
            'dueDate': '2026-12-15T00:00:00',
            'status': 'pending',
          },
          {
            'id': 'exam-2',
            'title': 'Colesterol',
            'category': 'Exame',
            'dueDate': '2026-12-20T00:00:00',
            'status': 'pending',
          }
        ]),
      );

      expect(summary.items, hasLength(2));
      expect(summary.items.map((item) => item.title),
          containsAll(['Hemograma', 'Colesterol']));
      expect(summary.exams, 2);
    });

    test('não esconde prevenção quando o compromisso vinculado foi concluído', () {
      final summary = buildUpcomingSummary(
        now: today,
        appointmentsJson: jsonEncode([
          {
            'id': 'appointment-1',
            'preventiveRecordId': 'exam-1',
            'name': 'Hemograma',
            'type': 'Exame',
            'date': '2026-12-15T08:30:00',
            'state': 'completed',
          }
        ]),
        preventiveJson: jsonEncode([
          {
            'id': 'exam-1',
            'title': 'Hemograma',
            'category': 'Exame',
            'dueDate': '2026-12-15T00:00:00',
            'status': 'pending',
          }
        ]),
      );

      expect(summary.items, hasLength(1));
      expect(summary.items.single.title, 'Hemograma');
    });

    test('ignora datas inválidas e compromissos passados', () {
      final summary = buildUpcomingSummary(
        now: today,
        appointmentsJson: jsonEncode([
          {'name': 'Data inválida', 'type': 'Consulta', 'date': 'inválida'},
          {'name': 'Passado', 'type': 'Consulta', 'date': '2026-12-08T09:00:00'},
          {'name': 'Hoje', 'type': 'Consulta', 'date': '2026-12-09T12:00:00'},
        ]),
        preventiveJson: 'json quebrado',
      );

      expect(summary.items, hasLength(1));
      expect(summary.items.single.title, 'Hoje');
      expect(summary.consultations, 1);
    });

    test('ordena os itens por data e conta somente os pendentes', () {
      final summary = buildUpcomingSummary(
        now: today,
        appointmentsJson: jsonEncode([
          {'name': 'Vacina', 'type': 'Vacina', 'date': '2026-12-18T09:00:00'},
          {'name': 'Consulta', 'type': 'Consulta', 'date': '2026-12-12T09:00:00'},
          {'name': 'Exame concluído', 'type': 'Exame', 'date': '2026-12-10T09:00:00', 'state': 'completed'},
        ]),
        preventiveJson: '[]',
      );

      expect(summary.items.map((item) => item.title).toList(),
          ['Consulta', 'Vacina']);
      expect(summary.consultations, 1);
      expect(summary.vaccines, 1);
      expect(summary.exams, 0);
    });
  });
}
