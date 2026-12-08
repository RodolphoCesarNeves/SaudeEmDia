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
  test('ectasia renal gera lembrete de avaliação renal individualizada',(){
    final p=PreventiveProfile(birthDate:DateTime(1980,1,1),sex:'Não informado',hasCervix:false,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,firstDegreeBreastOvarianHistory:false,highRiskSkin:false,
      hasRenalEctasia:true);
    final records=PreventiveRules.generate(p);
    expect(records.any((r)=>r.id.startsWith('renal_review_')),isTrue);
    expect(records.firstWhere((r)=>r.id.startsWith('renal_review_')).guidance,contains('não define DRC'));
  });
  test('antecedente pessoal ou familiar de câncer gera revisão individual sem prescrever exame',(){
    final p=PreventiveProfile(birthDate:DateTime(1980,1,1),sex:'Não informado',hasCervix:false,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,firstDegreeBreastOvarianHistory:false,highRiskSkin:false,
      personalCancerHistory:true,personalCancerType:'pele',firstDegreeCancerHistory:true,familyCancerType:'mama - mãe');
    final records=PreventiveRules.generate(p);
    expect(records.any((r)=>r.id.startsWith('oncology_followup_')),isTrue);
    expect(records.any((r)=>r.id.startsWith('family_cancer_review_')),isTrue);
  });

}
