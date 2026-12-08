import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/services/appointment_notification_service.dart';

void main() {
  group('AppointmentNotificationService.reminderMoments', () {
    test('gera um lembrete um dia antes e outro no horário da consulta', () {
      final appointment = DateTime(2026, 12, 20, 9);
      final moments =
          AppointmentNotificationService.reminderMoments(appointment);

      expect(moments, [
        DateTime(2026, 12, 19, 9),
        DateTime(2026, 12, 20, 9),
      ]);
    });

    test('preserva o horário informado no compromisso', () {
      final appointment = DateTime(2027, 1, 3, 14, 30);
      final moments =
          AppointmentNotificationService.reminderMoments(appointment);

      expect(moments.first, DateTime(2027, 1, 2, 14, 30));
      expect(moments.last, appointment);
    });
  });
}
