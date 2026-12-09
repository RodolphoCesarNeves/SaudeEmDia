import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/app.dart';
void main() {
 setUp(() => SharedPreferences.setMockInitialValues({}));
 testWidgets('renderiza identidade e navegação do app', (tester) async {
  await tester.pumpWidget(const SaudeEmDiaApp());
  expect(find.text('SAÚDE EM DIA'), findsOneWidget);
  expect(find.text('Encontrar'), findsOneWidget);
  expect(find.text('Agenda'), findsOneWidget);
  expect(find.text('Prevenção'), findsOneWidget);
 });
}
