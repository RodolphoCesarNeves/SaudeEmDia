import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/features/home/home_page.dart';

void main() {
  testWidgets('resumo conta apenas compromissos futuros pendentes', (tester) async {
    final today = DateTime.now();
    final past = DateTime(today.year, today.month, today.day - 2);
    final future = DateTime(today.year, today.month, today.day + 3);
    SharedPreferences.setMockInitialValues({
      'appointments_v1': jsonEncode([
        {'id': 'past', 'name': 'Consulta antiga', 'type': 'Consulta', 'date': past.toIso8601String(), 'state': 'planned'},
        {'id': 'future', 'name': 'Consulta futura', 'type': 'Consulta', 'date': future.toIso8601String(), 'state': 'planned'},
        {'id': 'done', 'name': 'Exame concluído', 'type': 'Exame', 'date': future.toIso8601String(), 'state': 'completed'},
      ]),
      'preventive_records_v1': jsonEncode([
        {'id': 'exam', 'title': 'Exame preventivo', 'category': 'Exame', 'dueDate': future.toIso8601String(), 'status': 'pending'},
        {'id': 'vaccine', 'title': 'Vacina anual', 'category': 'Vacina', 'dueDate': future.toIso8601String(), 'status': 'pending'},
      ]),
    });

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: HomePage(onNavigate: (_) {})),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Consulta futura'), findsOneWidget);
    expect(find.text('Consulta antiga'), findsNothing);
    expect(find.text('Exame concluído'), findsNothing);
    expect(find.text('1'), findsNWidgets(3));
  });
}
