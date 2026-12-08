import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/app.dart';

void main() {
  testWidgets('navegação inferior abre as quatro seções', (tester) async {
    await tester.pumpWidget(const SaudeEmDiaApp());
    await tester.tap(find.text('Encontrar'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('Encontrar atendimento'), findsOneWidget);

    await tester.tap(find.text('Agenda'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('Agenda'), findsWidgets);

    await tester.tap(find.text('Prevenção'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('Prevenção e exames'), findsOneWidget);

    await tester.tap(find.text('Resumo'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('SAÚDE EM DIA'), findsOneWidget);
  });
}
