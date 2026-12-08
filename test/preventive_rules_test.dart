import 'package:flutter_test/flutter_test.dart';
import 'package:saude_em_dia/domain/preventive_profile.dart';
import 'package:saude_em_dia/services/preventive_rules.dart';

void main(){
  test('perfil persiste data de nascimento e características clínicas',(){
    final profile=PreventiveProfile(birthDate:DateTime(1980,5,10),sex:'Feminino',hasCervix:true,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,firstDegreeBreastOvarianHistory:false,highRiskSkin:false);
    final restored=PreventiveProfile.fromJson(profile.toJson());
    expect(restored.age,profile.age);
    expect(restored.hasCervix,isTrue);
    expect(restored.sex,'Feminino');
  });
  test('regras incluem rastreamento cervical conforme idade e órgão presente',(){
    final profile=PreventiveProfile(birthDate:DateTime(1990,1,1),sex:'Feminino',hasCervix:true,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,firstDegreeBreastOvarianHistory:false,highRiskSkin:false);
    final records=PreventiveRules.generate(profile,yearsAhead:4);
    expect(records.any((r)=>r.id.startsWith('cervix_')),isTrue);
    expect(records.any((r)=>r.id.startsWith('prostate_')),isFalse);
  });
  test('perfil sem próstata não recebe recomendações prostáticas',(){
    final profile=PreventiveProfile(birthDate:DateTime(1960,1,1),sex:'Masculino',hasCervix:false,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:true,firstDegreeBreastOvarianHistory:false,highRiskSkin:false);
    expect(PreventiveRules.generate(profile).any((r)=>r.id.startsWith('prostate_')),isFalse);
  });
}
