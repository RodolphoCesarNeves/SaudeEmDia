import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/features/exams/exam_results_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('exam history page loads core controls and empty state', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ExamResultsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Resultados de exames'), findsOneWidget);
    expect(find.text('Cadastrar exame'), findsOneWidget);
    expect(find.text('Evolução dos resultados'), findsOneWidget);
    expect(find.text('Filtrar por tipo de exame'), findsOneWidget);
    expect(find.text('Filtrar por especialidade solicitante'), findsOneWidget);
    expect(find.textContaining('Cadastre ou importe resultados numéricos'), findsOneWidget);

    await tester.tap(find.text('Cadastrar exame'));
    await tester.pumpAndSettle();
    expect(find.text('Cadastrar resultado de exame'), findsOneWidget);
    expect(find.text('Laudo em PDF'), findsOneWidget);
    expect(find.textContaining('Resultados identificados / cadastrados (0)'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
  });

  testWidgets('user can insert, search, edit and delete an exam record', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ExamResultsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cadastrar exame'));
    await tester.pumpAndSettle();
    final complaintField = find.byWidgetPredicate((widget) =>
        widget is TextFormField &&
        widget.decoration.labelText == 'Queixa / motivo do exame');
    final specialtyFormField = find.byWidgetPredicate((widget) =>
        widget is TextFormField &&
        widget.decoration.labelText == 'Especialidade que solicitou o exame');
    await tester.enterText(complaintField, 'Check-up anual');
    await tester.enterText(specialtyFormField, 'Clínica Médica');
    await tester.tap(find.text('Salvar registro'));
    await tester.pumpAndSettle();

    expect(find.text('Hemograma completo'), findsAtLeastNWidgets(1));
    expect(find.textContaining('Check-up anual'), findsOneWidget);
    expect(find.text('Especialidade: Clínica Médica'), findsOneWidget);

    final specialtyField = find.byType(TextField).last;
    await tester.enterText(specialtyField, 'Cardiologia');
    await tester.pumpAndSettle();
    expect(find.textContaining('Cadastre ou importe resultados numéricos'), findsOneWidget);
    await tester.enterText(specialtyField, 'Clínica Médica');
    await tester.pumpAndSettle();
    expect(find.text('Queixa: Check-up anual'), findsOneWidget);
    await tester.enterText(specialtyField, '');
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField).first;
    await tester.enterText(searchField, 'sem resultado');
    await tester.pumpAndSettle();
    expect(find.text('Nenhum exame encontrado para os filtros selecionados.'), findsOneWidget);
    await tester.enterText(searchField, 'Check-up anual');
    await tester.pumpAndSettle();
    expect(find.text('Hemograma completo'), findsAtLeastNWidgets(1));

    await tester.enterText(searchField, '');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar dados'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate((widget) =>
          widget is TextFormField &&
          widget.decoration.labelText == 'Queixa / motivo do exame'),
      'Retorno anual',
    );
    await tester.tap(find.text('Salvar registro'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Retorno anual'), findsOneWidget);
    expect(find.textContaining('Check-up anual'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir registro'));
    await tester.pumpAndSettle();
    expect(find.text('Excluir exame?'), findsOneWidget);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Retorno anual'), findsNothing);
    expect(find.text('Nenhum exame encontrado para os filtros selecionados.'), findsOneWidget);
  });

  testWidgets('user can add a missing analyte manually after PDF review', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ExamResultsPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cadastrar exame'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate((widget) =>
          widget is TextFormField &&
          widget.decoration.labelText == 'Queixa / motivo do exame'),
      'Conferência manual',
    );
    await tester.enterText(
      find.byWidgetPredicate((widget) =>
          widget is TextFormField &&
          widget.decoration.labelText == 'Especialidade que solicitou o exame'),
      'Clínica Médica',
    );

    await tester.tap(find.byTooltip('Adicionar marcador'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog).last;
    final fields = find.descendant(of: dialog, matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'Vitamina B12');
    await tester.enterText(fields.at(1), '519');
    await tester.enterText(fields.at(2), 'pg/mL');
    await tester.tap(find.text('Salvar').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Vitamina B12'), findsOneWidget);
    expect(find.textContaining('519 pg/mL'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    final editDialog = find.byType(AlertDialog).last;
    await tester.enterText(find.descendant(of: editDialog, matching: find.byType(TextField)).at(1), '520');
    await tester.tap(find.text('Salvar').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('520 pg/mL'), findsOneWidget);

    await tester.tap(find.text('Salvar registro'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vitamina B12'), findsOneWidget);
    expect(find.textContaining('520 pg/mL'), findsOneWidget);
  });

  testWidgets('year navigation and chart controls remain interactive', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ExamResultsPage()));
    await tester.pumpAndSettle();
    final year = DateTime.now().year;
    expect(find.text('Histórico de $year'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('Histórico de ${year - 1}'), findsOneWidget);

    await tester.tap(find.text('Hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Histórico de $year'), findsOneWidget);
    expect(find.text('Cadastre ou importe resultados numéricos para montar o gráfico. Marcadores novos aparecem sem comparação até existir outro resultado do mesmo marcador.'), findsOneWidget);
  });
}
