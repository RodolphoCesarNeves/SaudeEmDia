import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/domain/exam_catalog.dart';
import 'package:saude_em_dia/domain/exam_result_record.dart';
import 'package:saude_em_dia/services/exam_result_parser.dart';

void main(){
  test('catalog contains requested laboratory and imaging categories',(){
    expect(ExamCatalog.all,contains('Hemograma completo'));
    expect(ExamCatalog.all,contains('Ressonância magnética de crânio/encéfalo'));
    expect(ExamCatalog.all,contains('Ultrassonografia abdominal total'));
    expect(ExamCatalog.categories,contains('Oftalmologia'));
  });

  test('extracts multiple analytes and values from report text',(){
    const report='''
Hemograma e bioquímica
Leucócitos: 7.000 /mm3\nHemoglobina glicada (HbA1c): 5,6 %
Colesterol LDL: 80 mg/dL
Glicemia de jejum: 90 mg/dL
Ferritina: 100 ng/mL
''';
    final values=ExamResultParser.parse(report);
    expect(values.map((e)=>e.name),containsAll(['Leucócitos','Colesterol LDL','Glicemia','Ferritina']));
    expect(values.firstWhere((e)=>e.name=='Colesterol LDL').numericValue,80);
    expect(values.firstWhere((e)=>e.name=='Ferritina').unit,'ng/mL');
    expect(values.firstWhere((e)=>e.name=='Leucócitos').numericValue,7000);
    expect(values.where((e)=>e.name=='Hemoglobina glicada'),hasLength(1));
    expect(values.firstWhere((e)=>e.name=='Hemoglobina glicada').numericValue,5.6);
  });

  test('new analytes appear without requiring previous values',(){
    const report='''Hemoglobina: 14,2 g/dL\nGlicose: 95 mg/dL''';
    final values=ExamResultParser.parse(report);
    expect(values,hasLength(2));
    expect(values.firstWhere((e)=>e.name=='Hemoglobina').numericValue,14.2);
  });

  test('exam record serializes PDF metadata and results',(){
    final record=ExamResultRecord(id:'e1',examType:'Hemograma completo',
      performedAt:DateTime(2025,4,10,8,30),specialty:'Clínica Médica',
      complaint:'Check-up',pdfPath:'/app/exam_pdfs/laudo.pdf',
      pdfFileName:'laudo.pdf',extractedText:'Hemoglobina: 14 g/dL',
      results:[const ExamAnalyteResult(id:'a1',name:'Hemoglobina',value:'14',unit:'g/dL',referenceRange:'12-16')]);
    final copy=ExamResultRecord.fromJson(record.toJson());
    expect(copy.examType,'Hemograma completo');
    expect(copy.performedAt,DateTime(2025,4,10,8,30));
    expect(copy.results.single.numericValue,14);
    expect(copy.pdfFileName,'laudo.pdf');
  });
}
