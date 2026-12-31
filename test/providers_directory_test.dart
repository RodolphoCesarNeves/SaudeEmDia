import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/features/providers/providers_page.dart';

void main() {
  testWidgets('exibe pesquisa local e ações separadas para estabelecimentos e profissionais',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProvidersPage())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Encontrar atendimento'), findsOneWidget);
    expect(find.text('Cadastros alimentados pela Agenda e Prevenção'), findsOneWidget);
    expect(find.text('Pesquisar estabelecimentos'), findsOneWidget);
    expect(find.text('Buscar nos meus cadastros locais'), findsOneWidget);
    expect(find.text('Plano de saúde aceito'), findsOneWidget);
    expect(find.text('Todos os planos'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Consultar profissionais no site do CFM'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('Consultar profissionais no site do CFM'), findsOneWidget);
    expect(find.text('Cadastro Nacional de Especialistas (MS)'), findsNothing);
    expect(find.text('Validar médico no CFM'), findsNothing);
    expect(find.text('Diretório de profissionais TD.med'), findsNothing);
  });
}
