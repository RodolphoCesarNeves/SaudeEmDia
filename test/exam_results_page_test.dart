import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/features/exams/exam_results_page.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  testWidgets('exam history page loads and offers new record action',(tester) async {
    await tester.pumpWidget(const MaterialApp(home:ExamResultsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Resultados de exames'),findsOneWidget);
    expect(find.text('Cadastrar exame'),findsOneWidget);
    expect(find.text('Evolução dos resultados'),findsOneWidget);
  });
}
