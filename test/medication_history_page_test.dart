import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/features/medications/medication_history_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('medication history screen shows search and add action', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MedicationHistoryPage()));
    await tester.pumpAndSettle();
    expect(find.text('Histórico de medicamentos'), findsOneWidget);
    expect(find.textContaining('Pesquisar medicamento'), findsOneWidget);
    expect(find.text('Adicionar'), findsOneWidget);
  });
}
