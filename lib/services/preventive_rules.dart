import '../domain/preventive_profile.dart';
import '../domain/preventive_record.dart';

/// Regras informativas baseadas em diretrizes brasileiras. Não substituem
/// avaliação individual nem transformam exames de check-up em obrigação.
class PreventiveRules {
  static List<PreventiveRecord> generate(PreventiveProfile profile,{int yearsAhead=4}) {
    final now=DateTime.now(); final out=<PreventiveRecord>[];
    for(var year=now.year;year<=now.year+yearsAhead;year++){
      final age=year-profile.birthDate.year;
      void add(String id,String title,String category,String guidance,String source,{int? month}) {
        final date=DateTime(year,month??now.month,1);
        if(date.isBefore(DateTime(now.year,now.month,1)))return;
        out.add(PreventiveRecord(id:'${id}_${year}',title:title,category:category,guidance:guidance,
          source:source,year:year,dueDate:date));
      }
      if(age>=18) {
        add('primary_care','Consulta de avaliação preventiva','Consulta',
          'Converse com a equipe de saúde sobre pressão arterial, vacinação, histórico e exames realmente indicados. Não há pacote universal anual de hemograma, glicemia ou colesterol.',
          'Ministério da Saúde — cuidado individualizado');
      }
      if(age>=18 && age<40 && year%2==0) {
        add('vision','Avaliação oftalmológica (se indicada)','Consulta',
          'Periodicidade deve considerar sintomas, doenças oculares, uso de óculos e orientação do oftalmologista.',
          'Avaliação individual; não é rastreamento universal anual.');
      }
      if(age>=40) {
        add('vision40','Revisar necessidade de avaliação oftalmológica','Consulta',
          'Agende avaliação conforme sintomas, histórico ocular e orientação profissional; não há periodicidade anual universal para todos.',
          'Avaliação individual.');
      }
      // Ectasia é alteração estrutural: não equivale automaticamente a DRC.
      if(profile.hasRenalEctasia || profile.firstDegreeKidneyDiseaseHistory) {
        add('renal_review','Revisão clínica da alteração/risco renal','Consulta',
          profile.hasRenalEctasia
            ? 'Você informou ectasia renal. Leve o laudo e exames anteriores a um clínico ou nefrologista para esclarecer causa e repercussão. Ectasia isolada não define DRC nem estabelece intervalo fixo de consultas ou exames.'
            : 'Histórico familiar de doença renal em parente de primeiro grau pode justificar avaliação individual. O profissional decidirá se são necessários creatinina/TFG, urina, albuminúria ou ultrassom.',
          'Ministério da Saúde — Linha de Cuidado da Doença Renal Crônica.');
      }
      if(profile.personalCancerHistory) {
        add('oncology_followup','Revisar plano de seguimento oncológico','Consulta',
          'Antecedente pessoal de câncer: ' + profile.personalCancerType + '. O seguimento depende do tipo, estágio, tratamento, tempo desde o diagnóstico e risco de recidiva. Confirme o plano com a equipe responsável; não aplicar rastreamento genérico.',
          'Plano individual de seguimento oncológico.');
      }
      if(profile.firstDegreeCancerHistory) {
        add('family_cancer_review','Avaliar histórico familiar de câncer','Consulta',
          'Histórico familiar informado: ' + profile.familyCancerType + '. Registre parentes afetados, tipo de câncer e idade ao diagnóstico. Alguns padrões podem indicar aconselhamento genético ou rastreamento antecipado; não antecipar exames sem avaliação.',
          'Avaliação individual de risco hereditário.');
      }
      if(profile.highRiskSkin) {
        add('skin','Avaliação dermatológica','Consulta',
          'Incluído porque você informou fator de risco cutâneo. Confirme intervalo com dermatologista.',
          'Avaliação individual por risco.');
      }
      // Diretriz brasileira 2026: rastreamento colorretal populacional 50–75;
      // FIT é teste primário no protocolo nacional. Colonoscopia é indicada
      // conforme resultado, risco ou decisão clínica, não automaticamente a cada 10 anos.
      if(age>=50 && age<=75 && !profile.firstDegreeColorectalHistory && (year-(profile.birthDate.year+50))%2==0) {
        add('colorectal','Rastreamento colorretal — discutir teste FIT','Exame',
          'Diretriz brasileira: população assintomática de 50 a 75 anos; teste imunoquímico fecal (FIT) a cada 2 anos. Resultado positivo exige investigação, geralmente colonoscopia. Histórico familiar de 1º grau requer avaliação individual e pode mudar o início/estratégia.',
          'INCA / Diretrizes Brasileiras de Rastreamento do Câncer de Cólon e Reto (2026).');
      }
      if(profile.hasCervix && age>=25 && age<=64 && (year-(profile.birthDate.year+25))%5==0) {
        add('cervix','Rastreamento do colo do útero — DNA-HPV','Exame',
          'Para pessoas com colo do útero entre 25 e 64 anos: teste molecular DNA-HPV; intervalo de 5 anos após resultado negativo. Implantação é gradual; confirme disponibilidade e histórico de exames. Citologia pode seguir protocolo local de transição.',
          'Ministério da Saúde — Diretrizes Brasileiras DNA-HPV (2025/2026).');
      }
      if(profile.sex=='Feminino' && age>=50 && age<=74 && (year-(profile.birthDate.year+50))%2==0) {
        add('mammogram','Mamografia de rastreamento','Exame',
          'SUS recomenda rastreamento populacional bienal entre 50 e 74 anos. Risco elevado, sintomas ou histórico familiar exigem avaliação individual e podem alterar a conduta.',
          'Ministério da Saúde / Nota Técnica 626/2025.');
      }
      if(profile.hasProstate && age>=50) {
        add('prostate_shared','Conversar sobre riscos e benefícios do PSA','Consulta',
          'Não é exame anual obrigatório. O Ministério da Saúde não recomenda rastreamento populacional indiscriminado; a decisão deve ser compartilhada após explicar benefícios, riscos e histórico familiar.',
          'Ministério da Saúde — PCDT Adenocarcinoma de Próstata (2026).');
      }
      if(profile.firstDegreeProstateHistory && profile.hasProstate && age>=45) {
        add('prostate_family','Avaliação individual de risco prostático','Consulta',
          'Histórico familiar em parente de primeiro grau é fator de risco. Procure avaliação individual; não iniciar PSA automaticamente.',
          'Ministério da Saúde — PCDT Adenocarcinoma de Próstata (2026).');
      }
      if(age>=65 && (year-(profile.birthDate.year+65))%2==0) {
        add('bone','Avaliar necessidade de densitometria óssea','Consulta',
          'A indicação depende de sexo, menopausa, fraturas prévias, uso de medicamentos e fatores de risco. Confirme com profissional.',
          'Avaliação clínica individual.');
      }
      if(profile.firstDegreeBreastOvarianHistory && age>=30) {
        add('breast_risk_review','Avaliação individual de risco mamário/hereditário','Consulta',
          'Histórico familiar de câncer de mama/ovário em parente de primeiro grau pode exigir avaliação de risco e estratégia individual. Não iniciar mamografia ou ressonância automaticamente.',
          'Ministério da Saúde — linha de cuidado do câncer de mama.');
      }
      if(profile.firstDegreeColorectalHistory && age>=40) {
        add('colorectal_family','Avaliação individual do histórico familiar colorretal','Consulta',
          'Histórico familiar de primeiro grau pode antecipar e modificar a estratégia de rastreamento. A periodicidade deve ser definida pelo médico; não aplicar automaticamente o intervalo populacional.',
          'INCA — diretrizes de rastreamento colorretal.');
      }
    }
    return out;
  }
}
