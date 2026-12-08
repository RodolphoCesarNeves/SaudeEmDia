import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/features/agenda/agenda_page.dart';

void main() {
  group('parseAppointmentDate', () {
    test('mantém horário de compromissos novos', () {
      expect(
        parseAppointmentDate('2026-12-20T14:35:00.000'),
        DateTime(2026, 12, 20, 14, 35),
      );
    });

    test('atribui 09:00 a registros antigos que só possuem data', () {
      expect(
        parseAppointmentDate('2026-12-20'),
        DateTime(2026, 12, 20, 9),
      );
    });
  });
}
