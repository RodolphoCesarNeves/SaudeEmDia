import '../domain/preventive_profile.dart';
import '../domain/preventive_record.dart';

/// Regras informativas baseadas em diretrizes brasileiras. Não substituem
/// avaliação individual nem transformam exames de check-up em obrigação.
class PreventiveRules {
  static List<PreventiveRecord> generate(PreventiveProfile profile,{int yearsAhead=20}) {
    final now=DateTime.now(); final out=<PreventiveRecord>[];
    for(var year=now.year;year<=now.year+yearsAhead;year++){
      final referenceDate = DateTime(year, now.month, now.day);
      final birthdayThisYear = DateTime(year, profile.birthDate.month, profile.birthDate.day);
      final age = year - profile.birthDate.year - (referenceDate.isBefore(birthdayThisYear) ? 1 : 0);
      void add(String id,String title,String category,String guidance,String source,{int? month,String specialty=''}) {
        final date=DateTime(year,month??now.month,1);
        if(date.isBefore(DateTime(now.year,now.month,1)))return;
        final resolvedSpecialty = specialty.isNotEmpty ? specialty :
            id.startsWith('renal') ? 'Nefrologia / Clínica Médica' :
            id.startsWith('oncology') ? 'Oncologia Clínica' :
            id.startsWith('family_cancer') ? 'Oncologia / Genética Médica' :
            id.startsWith('keratoconus') || id.startsWith('vision') ? 'Oftalmologia' :
            id.startsWith('skin') ? 'Dermatologia' :
            id.startsWith('breast') ? 'Mastologia / Genética Médica' :
            id.startsWith('colorectal') ? 'Gastroenterologia / Coloproctologia' :
            id.startsWith('cervix') ? 'Ginecologia' :
            id.startsWith('mammogram') ? 'Mastologia / Radiologia' :
            id.startsWith('bone') ? 'Endocrinologia / Reumatologia' : '';
        out.add(PreventiveRecord(id:'${id}_${year}',title:title,category:category,guidance:guidance,
          source:source,year:year,dueDate:date,specialty:resolvedSpecialty));
      }
      if(age>=18) {
        add('primary_care','Consulta com médico de família / clínico geral — avaliação preventiva','Consulta',
          'Avaliação de pressão arterial, vacinação, histórico pessoal e familiar e definição individual dos exames necessários. Não é um pacote automático de exames.',
          'Ministério da Saúde — cuidado individualizado',specialty:'Medicina de Família e Comunidade / Clínica Médica');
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
      if(profile.personalCancerHistory &&
          (profile.personalCancerLastFollowup == null || profile.personalCancerFollowupMonths == null)) {
        add('oncology_followup','Revisar plano de seguimento oncológico','Consulta',
          'Antecedente de câncer: ' + (profile.personalCancerSite.isEmpty ? profile.personalCancerType : profile.personalCancerSite) +
          '. Estágio: ' + (profile.personalCancerStage.isEmpty ? 'não informado' : profile.personalCancerStage) +
          '. O acompanhamento e os exames dependem do sítio, estágio, tratamento e tempo desde o diagnóstico. Cadastre o intervalo definido pela equipe de oncologia.',
          'Plano individual de seguimento oncológico — INCA.');
      }
      if(profile.firstDegreeCancerHistory) {
        add('family_cancer_review','Avaliar histórico familiar de câncer','Consulta',
          'Histórico familiar informado: ' + profile.familyCancerType + '. Registre parentes afetados, tipo de câncer e idade ao diagnóstico. Alguns padrões podem indicar aconselhamento genético ou rastreamento antecipado; não antecipar exames sem avaliação.',
          'Avaliação individual de risco hereditário.');
      }
      if(year == now.year && profile.hasKeratoconus) {
        add('keratoconus_review','Revisar acompanhamento do ceratocone','Consulta',
          'Ceratocone informado (' + profile.keratoconusEye + '). O intervalo depende da idade, gravidade, progressão documentada, alergia ocular e hábito de coçar os olhos. A agenda sugerida é apenas referência; o oftalmologista deve definir a periodicidade e os exames de topografia/tomografia.',
          'Consenso clínico ERN-EYE 2026 — seguimento individualizado.');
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
      // Uma única orientação para decisão compartilhada; não criar PSA/toque anual automático.
      final prostateAgeThreshold = profile.firstDegreeProstateHistory ? 45 : 50;
      // Agendar no ano civil em que a pessoa atinge a idade de referência,
      // mesmo quando o aniversário ainda ocorrerá mais adiante naquele ano.
      if(profile.hasProstate &&
          ((year==now.year && age>=prostateAgeThreshold) ||
           year==profile.birthDate.year+prostateAgeThreshold)) {
        add('prostate_shared','Consulta com urologista — avaliar risco de câncer de próstata','Consulta',
          'A partir de '+prostateAgeThreshold.toString()+' anos, converse com urologista sobre histórico familiar, sintomas, benefícios e riscos da detecção precoce. O Ministério da Saúde não recomenda rastreamento populacional indiscriminado. PSA (antígeno prostático específico) e toque retal não são exames obrigatórios ou anuais: só devem ser considerados após decisão compartilhada e avaliação clínica. Se houver sintomas urinários, procure avaliação sem aguardar idade de rastreamento.',
          'Ministério da Saúde / INCA — PCDT Adenocarcinoma de Próstata e orientação de detecção precoce.',
          specialty:'Urologia');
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
      if(year == now.year) {
        if(age < 25) {
          add('vaccine_review','Conferir carteira de vacinação conforme idade','Vacina',
            'Compare a carteira com o Calendário Nacional de Vacinação 2026. Doses e intervalos dependem da idade, vacinas anteriores, condições clínicas e contraindicações.',
            'Ministério da Saúde — Calendário Nacional de Vacinação 2026.');
        } else if(age < 60) {
          add('vaccine_review','Revisar vacinas do adulto (25–59 anos)','Vacina',
            'Conferir histórico de hepatite B, dT, tríplice viral e febre amarela, conforme doses anteriores, situação epidemiológica, ocupação e contraindicações. Não repetir esquema completo sem verificar a carteira.',
            'Ministério da Saúde — Calendário Nacional de Vacinação 2026.');
        } else {
          add('vaccine_review','Revisar vacinas para pessoas com 60 anos ou mais','Vacina',
            'Conferir influenza anual e vacinação contra COVID-19 conforme o esquema vigente, além de outras vacinas indicadas pelo PNI e condições clínicas. A indicação e o intervalo devem ser confirmados na sala de vacinação.',
            'Ministério da Saúde — Calendário Nacional de Vacinação 2026.');
        }
        if(profile.personalCancerHistory && (profile.undergoingCancerTreatment || profile.immunosuppressed)) {
          add('vaccine_special_review','Avaliação vacinal antes/durante tratamento oncológico','Vacina',
            'Tratamento oncológico ou imunossupressão pode alterar indicação, momento e segurança de vacinas, especialmente vacinas vivas. Solicite avaliação da oncologia e do CRIE antes de vacinar; não aplicar automaticamente.',
            'Ministério da Saúde — PNI / CRIE.');
        }
      }
      if(profile.firstDegreeColorectalHistory && age>=40) {
        add('colorectal_family','Avaliação individual do histórico familiar colorretal','Consulta',
          'Histórico familiar de primeiro grau pode antecipar e modificar a estratégia de rastreamento. A periodicidade deve ser definida pelo médico; não aplicar automaticamente o intervalo populacional.',
          'INCA — diretrizes de rastreamento colorretal.');
      }
    }

    // Seguimento do ceratocone: intervalo de referência ajustado por idade e risco.
    if (profile.hasKeratoconus) {
      final age = profile.age;
      final intervalMonths = age < 12 ? 3 : age < 20 ? 4 :
          profile.keratoconusProgression ? 3 :
          (profile.ocularAllergy || profile.eyeRubbing) ? 6 : 12;
      var due = profile.keratoconusLastReview ?? DateTime(now.year, now.month, 1);
      for (var i = 0; i < 24; i++) {
        due = DateTime(due.year, due.month + intervalMonths, 1);
        if (due.isAfter(DateTime(now.year + yearsAhead, now.month, 1))) break;
        if (!due.isBefore(DateTime(now.year, now.month, 1))) {
          out.add(PreventiveRecord(
            id: 'keratoconus_${due.year}_${due.month}',
            title: 'Acompanhamento oftalmológico — ceratocone',
            category: 'Consulta',
            guidance: 'Intervalo de $intervalMonths meses, considerando idade e fatores de risco registrados. Ajustar conforme topografia/tomografia, estabilidade e decisão do oftalmologista.',
            source: 'Consenso clínico ERN-EYE 2026 — intervalo individualizável.',
            year: due.year, dueDate: due,
          ));
        }
      }
    }

    // Agenda oncológica somente quando o intervalo foi definido pela equipe.
    if (profile.personalCancerHistory &&
        profile.personalCancerLastFollowup != null &&
        profile.personalCancerFollowupMonths != null &&
        profile.personalCancerFollowupMonths! > 0) {
      final interval = profile.personalCancerFollowupMonths!;
      var due = profile.personalCancerLastFollowup!;
      for (var i = 0; i < 48; i++) {
        due = DateTime(due.year, due.month + interval, 1);
        if (due.isAfter(DateTime(now.year + yearsAhead, 12, 31))) break;
        if (!due.isBefore(DateTime(now.year, now.month, 1))) {
          out.add(PreventiveRecord(
            id: 'oncology_followup_${due.year}_${due.month}',
            title: 'Seguimento oncológico — ' + (profile.personalCancerSite.isEmpty ? profile.personalCancerType : profile.personalCancerSite),
            category: 'Consulta',
            guidance: 'Intervalo de $interval meses informado como definido pela equipe assistente. Verificar exames apropriados ao sítio, estágio, tratamento e tempo desde o diagnóstico.',
            source: 'Plano individual de seguimento oncológico.',
            year: due.year, dueDate: due,
          ));
        }
      }
    }

    // PNI 2026: COVID-19 a cada 6 meses para pessoas >=60 anos e
    // imunocomprometidas. A data da última dose evita lembrete prematuro.
    if (profile.age >= 60 || profile.immunosuppressed) {
      final last = profile.lastCovidVaccine;
      final calculated = last == null ? DateTime(now.year, now.month, now.day) :
          DateTime(last.year, last.month + 6, last.day);
      final due = calculated.isBefore(now) ? DateTime(now.year, now.month, now.day) : calculated;
      if (!due.isAfter(DateTime(now.year + yearsAhead, 12, 31))) {
        out.add(PreventiveRecord(
          id: 'covid_vaccine_due_${due.year}_${due.month}',
          title: 'Conferir dose de COVID-19',
          category: 'Vacina',
          guidance: 'O PNI 2026 prevê dose periódica a cada 6 meses para pessoas com 60 anos ou mais e imunocomprometidas, respeitando intervalo mínimo de 6 meses desde a última dose. Confirmar carteira, produto e elegibilidade na sala de vacinação.',
          source: 'Ministério da Saúde — Calendário Nacional de Vacinação 2026.',
          year: due.year, dueDate: due,
        ));
      }
    }

    // PNI 2026: uma dose de influenza por temporada para pessoas >=60 anos.
    if (profile.age >= 60 &&
        (profile.lastInfluenzaVaccine == null || profile.lastInfluenzaVaccine!.year < now.year)) {
      out.add(PreventiveRecord(
        id: 'influenza_vaccine_${now.year}',
        title: 'Vacina influenza — temporada ${now.year}',
        category: 'Vacina',
        guidance: 'Para pessoas com 60 anos ou mais, o PNI recomenda uma dose anual por temporada. Confirmar se já recebeu a dose deste ano e verificar contraindicações.',
        source: 'Ministério da Saúde — Calendário Nacional de Vacinação 2026.',
        year: now.year, dueDate: DateTime(now.year, now.month, now.day),
      ));
    }
    // Saúde mental: usar apenas o intervalo explicitamente informado como
    // definido pelo profissional assistente; não inferir frequência clínica.
    if (profile.mentalHealthConditions.isNotEmpty &&
        profile.mentalHealthLastReview != null &&
        profile.mentalHealthFollowupMonths != null &&
        profile.mentalHealthFollowupMonths! > 0) {
      final interval = profile.mentalHealthFollowupMonths!;
      var due = profile.mentalHealthLastReview!;
      for (var i = 0; i < 120; i++) {
        due = DateTime(due.year, due.month + interval, 1);
        if (due.isAfter(DateTime(now.year + yearsAhead, 12, 31))) break;
        if (!due.isBefore(DateTime(now.year, now.month, 1))) {
          out.add(PreventiveRecord(
            id: 'mental_health_followup_${due.year}_${due.month}',
            title: 'Acompanhamento de saúde mental',
            category: 'Consulta',
            guidance: 'Condições informadas no perfil: ${profile.mentalHealthConditions.join(', ')}. Intervalo de ${interval} mês(es) registrado conforme orientação do profissional assistente. Ajuste o plano diretamente com a equipe de saúde.',
            source: 'Plano individual de acompanhamento informado pelo paciente.',
            year: due.year, dueDate: due,
            specialty: 'Psiquiatria / Psicologia',
          ));
        }
      }
    }

    return out;
  }
}
