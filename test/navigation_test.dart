import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('navegação horizontal disponibiliza todas as telas', (tester) async {
    await tester.pumpWidget(const SaudeEmDiaApp());
    await tester.pumpAndSettle();

    const labels = [
      'Encontrar',
      'Agenda',
      'Prevenção',
      'Favoritos',
      'Medicamentos',
      'Exames',
      'Vitaminas',
      'Backup',
      'Resumo',
    ];

    for (final label in labels) {
      final item = find.text(label).last;
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    // O loop termina no Resumo; selecione Backup explicitamente para validar
    // o conteúdo da página, sem depender acidentalmente da ordem da lista.
    final backup = find.text('Backup').last;
    await tester.ensureVisible(backup);
    await tester.tap(backup);
    await tester.pumpAndSettle();

    expect(find.text('Backup e restauração'), findsOneWidget);
    expect(find.text('Exportar backup JSON'), findsOneWidget);
  });
}
