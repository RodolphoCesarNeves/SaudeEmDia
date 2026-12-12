import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/domain/exam_catalog.dart';
import 'package:saude_em_dia/domain/exam_result_record.dart';
import 'package:saude_em_dia/services/exam_result_parser.dart';

void main() {
  test('catalog contains laboratory, imaging and specialty categories', () {
    expect(ExamCatalog.all, contains('Hemograma completo'));
    expect(ExamCatalog.all, contains('Ressonância magnética de crânio/encéfalo'));
    expect(ExamCatalog.all, contains('Ultrassonografia abdominal total'));
    expect(ExamCatalog.categories, contains('Oftalmologia'));
    expect(ExamCatalog.examsIn('Hematologia e coagulação'), contains('Hemograma completo'));
  });

  test('extracts multiple analytes, units and decimal comma', () {
    const report = '''
Hemograma e bioquímica
Leucócitos: 7.000 /mm3
Hemoglobina glicada (HbA1c): 5,6 %
Colesterol LDL: 80 mg/dL
Glicemia de jejum: 90 mg/dL
Ferritina: 100 ng/mL
''';
    final values = ExamResultParser.parse(report);
    expect(values.map((e) => e.name),
        containsAll(['Leucócitos', 'Colesterol LDL', 'Glicemia', 'Ferritina']));
    expect(values.firstWhere((e) => e.name == 'Colesterol LDL').numericValue, 80);
    expect(values.firstWhere((e) => e.name == 'Ferritina').unit, 'ng/mL');
    expect(values.firstWhere((e) => e.name == 'Leucócitos').numericValue, 7000);
    expect(values.where((e) => e.name == 'Hemoglobina glicada'), hasLength(1));
    expect(values.firstWhere((e) => e.name == 'Hemoglobina glicada').numericValue, 5.6);
  });

  test('extracts analytes without requiring historical values', () {
    const report = 'Hemoglobina: 14,2 g/dL\nGlicose: 95 mg/dL';
    final values = ExamResultParser.parse(report);
    expect(values, hasLength(2));
    expect(values.firstWhere((e) => e.name == 'Hemoglobina').numericValue, 14.2);
  });

  test('handles dot decimals and CRP while ignoring unknown labels', () {
    const report = '''TSH: 2.45 mIU/L
Potássio: 4,2 mmol/L
PCR: < 0,5 mg/L
Marcador inventado: 123''';
    final values = ExamResultParser.parse(report);
    expect(values, hasLength(3));
    expect(values.firstWhere((e) => e.name == 'TSH').numericValue, 2.45);
    expect(values.firstWhere((e) => e.name == 'Potássio').numericValue, 4.2);
    expect(values.firstWhere((e) => e.name == 'Proteína C reativa').numericValue, 0.5);
  });

  test('does not confuse HbA1c with hemoglobin', () {
    final values = ExamResultParser.parse(
        'Hemoglobina glicada (HbA1c): 5,6 %\nHemoglobina: 14,1 g/dL');
    expect(values, hasLength(2));
    expect(values.firstWhere((e) => e.name == 'Hemoglobina glicada').numericValue, 5.6);
    expect(values.firstWhere((e) => e.name == 'Hemoglobina').numericValue, 14.1);
  });


  test('parses LDL and vitamin D from a multi-page Análisis report without reference values', () {
    const report = '''
COLESTEROL - HDL                         33,0             mg/dL
Valores de Referencia: Adultos acima de 20 anos: Desejável com jejum > 40
COLESTEROL LDL                           130,0            mg/dl
Valores de Referência: Para pacientes com risco baixo: < 130 mg/dL
Resultados Anteriores: 22/11/24 (122,0)
TRIGLICERIDES
RESULTADO                                181,0            mg/dl
Valor de Referência: Desejável < 150
VITAMINA D - 25 HIDROXI
RESULTADO                                 43                          ng/mL
Resultados Anteriores: 22/11/24 (24)05/01/21 (28)
''';
    final values = ExamResultParser.parse(report);
    expect(values.firstWhere((e) => e.name == 'Colesterol LDL').numericValue, 130);
    expect(values.firstWhere((e) => e.name == 'Colesterol HDL').numericValue, 33);
    expect(values.firstWhere((e) => e.name == 'Triglicerídeos').numericValue, 181);
    expect(values.firstWhere((e) => e.name == 'Vitamina D (25-OH)').numericValue, 43);
  });

  test('recognizes chemistry markers from the 16-page report', () {
    const report = '''
COLESTEROL HDL 29 mg/dL
COLESTEROL LDL 138 mg/dL
TRIGLICERIDEOS 134 mg/dL
25-HIDROXIVITAMINA D 33,9 ng/mL
FERRITINA 912 microg/L
VITAMINA B12 519 ng/L
ACIDO FOLICO 7,96 ng/mL
CREATININA 1,15 mg/dL
UREIA 37 mg/dL
ASPARTATO AMINO TRANSFERASE 28 U/L
ALANINA AMINO TRANSFERASE 41 U/L
''';
    final values = ExamResultParser.parse(report);
    expect(values.firstWhere((e) => e.name == 'Vitamina D (25-OH)').numericValue, 33.9);
    expect(values.firstWhere((e) => e.name == 'Ferritina').numericValue, 912);
    expect(values.firstWhere((e) => e.name == 'Vitamina B12').numericValue, 519);
    expect(values.firstWhere((e) => e.name == 'Creatinina').numericValue, 1.15);
    expect(values.firstWhere((e) => e.name == 'TGO (AST)').numericValue, 28);
    expect(values.firstWhere((e) => e.name == 'TGP (ALT)').numericValue, 41);
  });

  test('serializes exam record, PDF metadata and analytes', () {
    final record = ExamResultRecord(
      id: 'e1',
      examType: 'Hemograma completo',
      performedAt: DateTime(2025, 4, 10, 8, 30),
      specialty: 'Clínica Médica',
      complaint: 'Check-up',
      pdfPath: '/app/exam_pdfs/laudo.pdf',
      pdfFileName: 'laudo.pdf',
      extractedText: 'Hemoglobina: 14 g/dL',
      results: [const ExamAnalyteResult(
        id: 'a1', name: 'Hemoglobina', value: '14',
        unit: 'g/dL', referenceRange: '12-16',
      )],
    );
    final copy = ExamResultRecord.fromJson(record.toJson());
    expect(copy.examType, 'Hemograma completo');
    expect(copy.performedAt, DateTime(2025, 4, 10, 8, 30));
    expect(copy.results.single.numericValue, 14);
    expect(copy.pdfFileName, 'laudo.pdf');
  });
}
