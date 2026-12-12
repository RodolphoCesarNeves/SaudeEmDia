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

  test('recognizes Spanish spelling TRIGLICERIDES when OCR omits the final O', () {
    const report = 'TRIGLICERIDES\\nRESULTADO 181,0 mg/dL';
    final values = ExamResultParser.parse(report);
    expect(values.single.name, 'Triglicerídeos');
    expect(values.single.numericValue, 181);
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


  test('recognizes scanned Centro de Diagnostico report OCR text across hematology and chemistry pages', () {
    const report = '''
HEMOGRAMA COMPLETO
Hematocrito 41,30 %
Hemoglobina 14,70 g/dL
Hemacias 4,74 milhoes/mm3
RDW 11,20
Volume Corpuscular Medio (VCM) 87,13
Hemoglobina Corp. Media (HCM) 29,74
Concentracao Hemoglobina (CHCM) 34,14
Leucocitos 6.120 /mm3
Segmentados 60,3 % 3690,36 /mm3
Eosinofilos 2,3 % 140,76 /mm3
Basofilos 0,0 % 0 /mm3
Linfocitos 28,4 % 1738,08 /mm3
Monocitos 6,0 % 367,2 /mm3
Contagem de Plaquetas 281 mil/mm3
VPM 10,2 fL
Hemoglobina Glicada (A1C) RESULTADO 4,5 %
Glicemia Media Estimada 82,45
Ureia 37 mg/dL
Creatinina 1,15 mg/dL
Acido Urico 6,5 mg/dL
Cistatina C 0,75 mg/L
Colesterol Total 192 mg/dL
Colesterol HDL 29 mg/dL
Colesterol LDL 138 mg/dL
Triglicerides 134 mg/dL
AST/TGO 28 U/L
ALT/TGP 41 U/L
Gama GT 38 U/L
Bilirrubina Total 1,17 mg/dL
Bilirrubina Direta 0,38 mg/dL
Bilirrubina Indireta 0,79 mg/dL
Fosfatase Alcalina 75 U/L
Sodio 140,00 mEq/L
Potassio 4,20 mEq/L
Reserva Alcalina 29,00 mEq/L
Calcio 10,08 mg/dL
25-Hidroxivitamina D 33,9 ng/mL
Fosforo 3,6 mg/dL
Ferro Serico 127,74 mcg/dL
Indice de Saturacao da Transferrina 42,97 %
Ferritina Serica 912 microg/L
Albumina Dosagem 4,91 g/dL
Proteinas Totais 7,00 g/dL
Paratormonio Molecula Intacta 42,0 pg/mL
T4 Livre 1,3 ng/dL
TSH Ultra Sensivel 3,00 mUI/L
''';
    final values = ExamResultParser.parse(report);
    double value(String name) => values.firstWhere((e) => e.name == name).numericValue!;
    expect(value('Hematócrito'), 41.30);
    expect(value('Hemoglobina'), 14.70);
    expect(value('VCM'), 87.13);
    expect(value('Leucócitos'), 6120);
    expect(value('Plaquetas'), 281);
    expect(value('Ureia'), 37);
    expect(value('Creatinina'), 1.15);
    expect(value('Cistatina C'), 0.75);
    expect(value('Colesterol total'), 192);
    expect(value('Colesterol HDL'), 29);
    expect(value('Colesterol LDL'), 138);
    expect(value('Triglicerídeos'), 134);
    expect(value('TGO (AST)'), 28);
    expect(value('TGP (ALT)'), 41);
    expect(value('Gama-GT'), 38);
    expect(value('Bilirrubina total'), 1.17);
    expect(value('Bilirrubina direta'), 0.38);
    expect(value('Bilirrubina indireta'), 0.79);
    expect(value('Sódio'), 140);
    expect(value('Potássio'), 4.20);
    expect(value('Vitamina D (25-OH)'), 33.9);
    expect(value('Fósforo'), 3.6);
    expect(value('Ferro sérico'), 127.74);
    expect(value('Ferritina'), 912);
    expect(value('Albumina'), 4.91);
    expect(value('Proteínas totais'), 7);
    expect(value('PTH'), 42);
    expect(value('T4 livre'), 1.3);
    expect(value('TSH'), 3);
  });


  test('reads a result placed two lines below the analyte label', () {
    const report = '''
HEMOGLOBINA GLICADA (A1C)
RESULTADO:
4,5 %
Valores de Referência: Normal abaixo de 5,7%
''';
    final values = ExamResultParser.parse(report);
    expect(values.single.name, 'Hemoglobina glicada');
    expect(values.single.numericValue, 4.5);
  });

  test('recognizes additional analytes and qualitative urinalysis from scanned pages', () {
    const report = '''
ACIDO FOLICO 7,96 ng/mL
VITAMINA B12 519 ng/L
APOLIPOPROTEINA B 108 mg/dL
LIPOPROTEINA - Lp(a) 40,6 mg/dL
SUMARIO DE URINA
MICROALBUMINURIA - Relacao Albumina/Creatinina RESULTADO 11 mg/g de creatinina
COR Amarelo Citrino
ASPECTO Limpido
pH 6,0
DENSIDADE 1.024
PROTEINAS Ausente
GLICOSE Ausente
CORPOS CETONICOS Ausente
HEMOGLOBINA Ausente
BILIRRUBINA Ausente
UROBILINOGENIO Normal
NITRITO Negativo
BACTERIAS Ausentes
''';
    final values = ExamResultParser.parse(report);
    double numeric(String name) => values.firstWhere((e) => e.name == name).numericValue!;
    String qualitative(String name) => values.firstWhere((e) => e.name == name).value;
    expect(numeric('Ácido fólico'), 7.96);
    expect(numeric('Vitamina B12'), 519);
    expect(numeric('Apolipoproteína B'), 108);
    expect(numeric('Lipoproteína (a)'), 40.6);
    expect(numeric('Relação albumina/creatinina'), 11);
    expect(qualitative('Cor da urina'), contains('amarelo'));
    expect(qualitative('Aspecto urinário'), 'limpido');
    expect(numeric('pH urinário'), 6);
    expect(numeric('Densidade urinária'), 1.024);
    expect(qualitative('Proteína urinária'), 'ausente');
    expect(qualitative('Glicose urinária'), 'ausente');
    expect(qualitative('Hemoglobina urinária'), 'ausente');
    expect(qualitative('Bilirrubina urinária'), 'ausente');
    expect(qualitative('Nitrito urinário'), 'negativo');
    expect(qualitative('Bactérias urinárias'), 'ausentes');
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
