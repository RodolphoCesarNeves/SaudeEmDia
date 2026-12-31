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

    expect(find.text('Encontrar atendimento'), findsOneWidget);
    expect(find.text('Cadastros alimentados pela Agenda e Prevenção'), findsOneWidget);
    expect(find.text('Pesquisar estabelecimentos'), findsOneWidget);
    expect(find.text('Pesquisar profissionais de saúde'), findsOneWidget);
    expect(find.text('Cadastro Nacional de Especialistas (MS)'), findsNothing);
    expect(find.text('Validar médico no CFM'), findsNothing);
    expect(find.text('Diretório de profissionais TD.med'), findsNothing);
  });
}
