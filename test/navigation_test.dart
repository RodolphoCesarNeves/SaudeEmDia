import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('navegação horizontal disponibiliza todas as telas', (tester) async {
    await tester.pumpWidget(const SaudeEmDiaApp());
    await tester.pumpAndSettle();

    for (final label in [
      'Encontrar',
      'Agenda',
      'Prevenção',
      'Favoritos',
      'Medicamentos',
      'Exames',
      'Vitaminas',
      'Backup',
      'Resumo',
    ]) {
      final item = find.text(label).last;
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    expect(find.text('Backup e restauração'), findsOneWidget);
    expect(find.text('Exportar backup JSON'), findsOneWidget);
  });
}
