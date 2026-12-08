import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saude_em_dia/domain/exam_result_record.dart';
import 'package:saude_em_dia/services/exam_result_repository.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(()=>SharedPreferences.setMockInitialValues({}));
  test('exam repository saves and restores year-separated history records',() async {
    final repository=ExamResultRepository();
    final record=ExamResultRecord(id:'exam-2025',examType:'Hemograma completo',
      performedAt:DateTime(2025,6,10,9),specialty:'Clínica Médica',
      complaint:'Check-up',pdfPath:'',pdfFileName:'',extractedText:'',
      results:[const ExamAnalyteResult(id:'a1',name:'Glicemia',value:'90',unit:'mg/dL',referenceRange:'70-99')]);
    await repository.save([record]);
    final restored=await repository.load();
    expect(restored,hasLength(1));
    expect(restored.single.performedAt.year,2025);
    expect(restored.single.results.single.value,'90');
  });
}
