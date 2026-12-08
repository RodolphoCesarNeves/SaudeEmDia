import 'package:flutter/material.dart';
import 'app.dart';
import 'services/appointment_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppointmentNotificationService.instance.initialize();
  runApp(const SaudeEmDiaApp());
}
