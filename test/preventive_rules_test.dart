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

  test('ceratocone usa intervalo mais curto quando há progressão documentada', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 30, 1, 1), sex: 'Não informado',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
      hasKeratoconus: true, keratoconusProgression: true,
      keratoconusEye: 'Ambos', keratoconusLastReview: DateTime(now.year, now.month, 1),
    );
    final records = PreventiveRules.generate(p);
    final next = records.firstWhere((r) => r.id.startsWith('keratoconus_20'));
    expect(next.dueDate, DateTime(now.year, now.month + 3, 1));
    expect(next.guidance, contains('3 meses'));
  });

  test('perfil de 60 anos ou mais recebe revisão vacinal conforme PNI', () {
    final p = PreventiveProfile(
      birthDate: DateTime(DateTime.now().year - 65, 1, 1), sex: 'Não informado',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
    );
    final records = PreventiveRules.generate(p);
    final vaccine = records.firstWhere((r) => r.id.startsWith('vaccine_review_'));
    expect(vaccine.title, contains('60 anos'));
    expect(vaccine.guidance, contains('influenza'));
  });

  test('agenda oncológica respeita intervalo informado pela equipe assistente', () {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month - 1, 1);
    final p = PreventiveProfile(
      birthDate: DateTime(1970, 1, 1), sex: 'Não informado',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
      personalCancerHistory: true, personalCancerSite: 'Mama',
      personalCancerStage: 'II', personalCancerLastFollowup: last,
      personalCancerFollowupMonths: 3,
    );
    final records = PreventiveRules.generate(p);
    expect(records.any((r) => r.id.startsWith('oncology_followup_')), isTrue);
    expect(records.firstWhere((r) => r.id.startsWith('oncology_followup_')).title, contains('Mama'));
  });

  test('imunossupressão agenda conferência da dose COVID-19 após 6 meses', () {
    final now = DateTime.now();
    final last = DateTime(now.year, now.month - 8, 10);
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 35, 1, 1), sex: 'Não informado',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
      immunosuppressed: true, lastCovidVaccine: last,
    );
    final records = PreventiveRules.generate(p);
    expect(records.any((r) => r.id.startsWith('covid_vaccine_due_')), isTrue);
  });

  test('vacina influenza anual não é repetida se já registrada no ano', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 65, 1, 1), sex: 'Não informado',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
      lastInfluenzaVaccine: DateTime(now.year, 3, 10),
    );
    final records = PreventiveRules.generate(p);
    expect(records.any((r) => r.id.startsWith('influenza_vaccine_')), isFalse);
  });

  test('planejamento preventivo inclui horizonte superior a cinco anos', () {
    final now = DateTime.now();
    final profile = PreventiveProfile(
      birthDate: DateTime(now.year - 35, 1, 1), sex: 'Feminino',
      hasCervix: true, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
    );
    final records = PreventiveRules.generate(profile);
    expect(records.any((r) => r.year >= now.year + 6), isTrue);
  });

  test('mental health follow-up is generated only with clinician-defined interval', () {
    final now=DateTime.now();
    final profile=PreventiveProfile(
      birthDate:DateTime(now.year-32,1,1),sex:'Não informado',
      hasCervix:false,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,
      firstDegreeBreastOvarianHistory:false,highRiskSkin:false,
      mentalHealthConditions:['Ansiedade','TDAH'],
      mentalHealthLastReview:DateTime(now.year,now.month-1,1),
      mentalHealthFollowupMonths:3,
    );
    final records=PreventiveRules.generate(profile);
    final followup=records.where((r)=>r.id.startsWith('mental_health_followup_'));
    expect(followup,isNotEmpty);
    expect(followup.first.guidance,contains('Ansiedade, TDAH'));
    expect(followup.first.specialty,'Psiquiatria / Psicologia');
  });

  test('mental health conditions alone do not invent a follow-up interval', () {
    final now=DateTime.now();
    final profile=PreventiveProfile(
      birthDate:DateTime(now.year-32,1,1),sex:'Não informado',
      hasCervix:false,hasProstate:false,
      firstDegreeColorectalHistory:false,firstDegreeProstateHistory:false,
      firstDegreeBreastOvarianHistory:false,highRiskSkin:false,
      mentalHealthConditions:['Depressão'],
    );
    expect(PreventiveRules.generate(profile).any((r)=>r.id.startsWith('mental_health_followup_')),isFalse);
    final restored=PreventiveProfile.fromJson(profile.toJson());
    expect(restored.mentalHealthConditions,['Depressão']);
  });

  test('próstata gera uma única orientação de decisão compartilhada a partir dos 50 anos', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 50, 1, 1), sex: 'Masculino',
      hasCervix: false, hasProstate: true,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
    );
    final prostate = PreventiveRules.generate(p).where((r) => r.id.startsWith('prostate_shared')).toList();
    expect(prostate, hasLength(1));
    expect(prostate.single.specialty, 'Urologia');
    expect(prostate.single.guidance, contains('não são exames obrigatórios ou anuais'));
  });

  test('histórico de câncer de próstata em familiar de primeiro grau antecipa avaliação para 45 anos', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 45, 1, 1), sex: 'Masculino',
      hasCervix: false, hasProstate: true,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: true,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
    );
    final prostate = PreventiveRules.generate(p).where((r) => r.id.startsWith('prostate_shared'));
    expect(prostate, hasLength(1));
    expect(prostate.single.guidance, contains('A partir de 45 anos'));
  });

  test('perfil sem próstata não recebe orientação urológica de rastreamento prostático', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 60, 1, 1), sex: 'Masculino',
      hasCervix: false, hasProstate: false,
      firstDegreeColorectalHistory: false, firstDegreeProstateHistory: true,
      firstDegreeBreastOvarianHistory: false, highRiskSkin: false,
    );
    expect(PreventiveRules.generate(p).any((r) => r.id == 'prostate_shared'), isFalse);
  });

  test('histórico familiar gera avaliação urológica no ano em que completa 45 anos', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 44, 12, 31),
      sex: 'Masculino',
      hasCervix: false,
      hasProstate: true,
      firstDegreeColorectalHistory: false,
      firstDegreeProstateHistory: true,
      firstDegreeBreastOvarianHistory: false,
      highRiskSkin: false,
    );
    final records = PreventiveRules.generate(p);
    final prostate = records.where((r) => r.id.startsWith('prostate_shared')).toList();
    expect(prostate, hasLength(1));
    expect(prostate.single.year, now.year + 1);
    expect(prostate.single.specialty, 'Urologia');
  });

  test('horizonte preventivo padrão alcança vinte anos', () {
    final now = DateTime.now();
    final p = PreventiveProfile(
      birthDate: DateTime(now.year - 40, 1, 1),
      sex: 'Não informado',
      hasCervix: false,
      hasProstate: false,
      firstDegreeColorectalHistory: false,
      firstDegreeProstateHistory: false,
      firstDegreeBreastOvarianHistory: false,
      highRiskSkin: false,
    );
    final records = PreventiveRules.generate(p);
    expect(records.any((r) => r.year >= now.year + 15), isTrue);
  });

  test('perfil masculino legado sem campo hasProstate recupera presença prostática', () {
    final legacy = <String, dynamic>{
      'birthDate': DateTime(1970, 1, 1).toIso8601String(),
      'sex': 'Masculino',
    };
    final profile = PreventiveProfile.fromJson(legacy);
    expect(profile.hasProstate, isTrue);
  });
}
