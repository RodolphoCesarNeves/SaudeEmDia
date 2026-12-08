import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('navegação inferior seleciona as quatro seções', (tester) async {
    await tester.pumpWidget(const SaudeEmDiaApp());

    final navigation = find.byType(NavigationBar);
    expect(navigation, findsOneWidget);
    expect(tester.widget<NavigationBar>(navigation).selectedIndex, 0);

    for (final entry in <(String, int)>[
      ('Encontrar', 1),
      ('Agenda', 2),
      ('Prevenção', 3),
      ('Favoritos', 4),
      ('Resumo', 0),
    ]) {
      await tester.tap(find.text(entry.$1).last);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      expect(
        tester.widget<NavigationBar>(navigation).selectedIndex,
        entry.$2,
        reason: 'A seção ${entry.$1} deve ficar selecionada',
      );
    }
  });
}
