import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Lembretes locais para consultas, exames e vacinas.
/// Agenda dois alertas por compromisso: 1 dia antes e no dia marcado.
class AppointmentNotificationService {
  AppointmentNotificationService._();
  static final AppointmentNotificationService instance =
      AppointmentNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'appointment_reminders';
  static const _channelName = 'Lembretes de consultas';

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    // Sumé/PB utiliza o fuso de Fortaleza.
    tz.setLocalLocation(tz.getLocation('America/Fortaleza'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Avisos de consultas, exames e vacinas agendados.',
      importance: Importance.high,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  int _baseId(String appointmentId) {
    var hash = 0;
    for (final unit in appointmentId.codeUnits) {
      hash = (hash * 31 + unit) & 0x3fffffff;
    }
    return hash * 2;
  }

  /// Horários calculados para permitir teste unitário sem depender do Android.
  static List<DateTime> reminderMoments(DateTime appointment) => [
        appointment.subtract(const Duration(days: 1)),
        appointment,
      ];

  Future<void> schedule({
    required String id,
    required String title,
    required String type,
    required DateTime date,
    String doctor = '',
    String place = '',
  }) async {
    await initialize();
    await cancel(id);
    final now = DateTime.now();
    final moments = reminderMoments(date);
    final detail = [doctor, place]
        .where((part) => part.trim().isNotEmpty)
        .join(' • ');
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Lembretes um dia antes e no dia do compromisso.',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    );
    const details = NotificationDetails(android: androidDetails);
    for (var index = 0; index < moments.length; index++) {
      final moment = moments[index];
      if (!moment.isAfter(now)) continue;
      final sameDay = index == 1;
      final heading = sameDay
          ? 'É hoje: $title'
          : 'Lembrete para amanhã: $title';
      final message = [
        type,
        if (detail.isNotEmpty) detail,
        sameDay ? 'Seu compromisso está marcado para hoje.' : 'Seu compromisso será amanhã.',
      ].join(' • ');
      await _plugin.zonedSchedule(
        _baseId(id) + index,
        heading,
        message,
        tz.TZDateTime.from(moment, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: id,
      );
    }
  }

  Future<void> cancel(String id) async {
    await initialize();
    final base = _baseId(id);
    await _plugin.cancel(base);
    await _plugin.cancel(base + 1);
  }
}
