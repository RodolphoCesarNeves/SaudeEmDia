import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/features/providers/providers_page.dart';

void main() {
  testWidgets('exibe fontes alternativas para localizar e validar médicos',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProvidersPage())),
    );

    expect(
      find.text('Cadastro Nacional de Especialistas (MS)'),
      findsOneWidget,
    );
    expect(find.text('Validar médico no CFM'), findsOneWidget);
    expect(find.text('Diretório de profissionais TD.med'), findsOneWidget);
  });
}
