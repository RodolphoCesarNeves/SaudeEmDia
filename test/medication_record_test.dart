import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/domain/medication_record.dart';

void main(){
 test('prescription details survive serialization',(){
  final r=MedicationRecord(id:'m1',complaint:'Dor',medicationName:'Medicamento X',
   presentation:'Gotas',concentration:'20 mg/mL',productType:'Genérico',physician:'Dra. Ana',
   specialty:'Clínica Médica',prescribedAt:DateTime(2026,12,8,14,30),doseAmount:'10',
   doseUnit:'gota(s)',timesPerDay:3,durationDays:7,quantity:'1',quantityUnit:'frasco(s)',
   instructions:'Conforme receita');
  final copy=MedicationRecord.fromJson(r.toJson());
  expect(copy.medicationName,'Medicamento X');expect(copy.productType,'Genérico');
  expect(copy.timesPerDay,3);expect(copy.expectedEndDate,DateTime(2026,12,14,14,30));
 });
 test('missing optional fields are backward compatible',(){
  final r=MedicationRecord.fromJson({'id':'old','medicationName':'X'});
  expect(r.timesPerDay,1);expect(r.durationDays,0);expect(r.productType,'Não informado');
 });
}
