class ExamCatalog {
  static const Map<String, String> _groups = {
    'Hematologia e coagulação': '''
Hemograma completo
Coagulograma
Tempo de protrombina (TAP)
Tempo de tromboplastina parcial ativada (TTPA)
Fibrinogênio
Dímero-D
Velocidade de hemossedimentação (VHS)
Proteína C reativa (PCR)
Tipagem sanguínea (ABO e Fator Rh)
Teste de Coombs direto
Teste de Coombs indireto
Eletroforese de hemoglobina
Mielograma
Biópsia de medula óssea
''',
    'Glicemia, metabolismo e lipídios': '''
Glicemia de jejum
Hemoglobina glicada (HbA1c)
Curva glicêmica (TOTG)
Insulina basal
Índice HOMA-IR
Colesterol total e frações (HDL, LDL, VLDL)
Triglicerídeos
Apolipoproteína A1
Apolipoproteína B
''',
    'Função renal e eletrólitos': '''
Ureia
Creatinina
Taxa de filtração glomerular (TFG)
Ácido úrico
Sódio
Potássio
Cálcio total
Cálcio iônico
Magnésio
Fósforo
Cloreto
Exame sumário de urina (EAS / urina tipo 1)
Urocultura com antibiograma
Microalbuminúria
Proteinúria de 24 horas
Clearance de creatinina
''',
    'Vitaminas, ferro e minerais': '''
Ferro sérico
Ferritina
Transferrina
Índice de saturação da transferrina
Vitamina B12
Ácido fólico
Vitamina D (25-OH)
Vitamina C
Vitamina A
Vitamina E
Zinco
''',
    'Função hepática, muscular e cardíaca': '''
TGO (AST)
TGP (ALT)
Gama-GT (GGT)
Fosfatase alcalina
Bilirrubinas totais e frações
Albumina
Proteínas totais e frações
Amilase
Lipase
Lactato desidrogenase (LDH)
Creatinoquinase (CPK)
Troponina
Peptídeo natriurético (BNP / NT-proBNP)
''',
    'Hormônios e marcadores': '''
TSH
T4 livre
T4 total
T3 livre
T3 total
Anti-TPO
Anti-tireoglobulina
Paratormônio (PTH)
Cortisol basal
ACTH
Hormônio do crescimento (GH)
IGF-1
Prolactina
FSH
LH
Estradiol
Progesterona
Testosterona total
Testosterona livre
SHBG
DHEA-S
Beta-HCG quantitativo
Beta-HCG qualitativo
PSA total
PSA livre
Relação PSA livre/total
CA-125
CA 19-9
CA 15-3
CEA
Alfafetoproteína (AFP)
''',
    'Imunologia, sorologias e alergias': '''
Sorologia para HIV 1 e 2
Hepatite A (anti-HAV IgM e IgG)
Hepatite B (HBsAg, anti-HBs, anti-HBc)
Hepatite C (anti-HCV)
VDRL
FTA-ABS
Toxoplasmose (IgM e IgG)
Citomegalovírus (IgM e IgG)
Rubéola (IgM e IgG)
Dengue (NS1, IgM e IgG)
Chikungunya
Zika
Fator antinuclear (FAN)
Fator reumatoide
Anti-CCP
Complemento C3 e C4
Imunoglobulinas (IgA, IgE, IgG, IgM)
Teste alérgico (Prick Test / IgE específica)
Eletroforese de proteínas
''',
    'Fezes e gastroenterologia': '''
Exame parasitológico de fezes (EPF)
Pesquisa de sangue oculto nas fezes
Coprocultura
Calprotectina fecal
Endoscopia digestiva alta (EDA)
Colonoscopia
Retossigmoidoscopia
Cápsula endoscópica
Manometria esofágica
pHmetria esofágica de 24 horas
Teste respiratório de intolerância à lactose e SIBO
''',
    'Ultrassonografia e Doppler': '''
Ultrassonografia abdominal total
Ultrassonografia de abdome superior
Ultrassonografia de vias urinárias e rins
Ultrassonografia pélvica (suprapúbica e transvaginal)
Ultrassonografia obstétrica
Ultrassonografia morfológica
Ultrassonografia de mama e axilas
Ultrassonografia de tireoide com Doppler
Ultrassonografia de próstata (via abdominal e transretal)
Ultrassonografia articular (ombro, joelho, tornozelo, punho, quadril)
Ultrassonografia de partes moles
Ultrassonografia Doppler de carótidas e vertebrais
Ultrassonografia Doppler venoso e arterial de membros inferiores e superiores
Ultrassonografia Doppler hepático e renal
''',
    'Radiologia, tomografia e ressonância': '''
Radiografia (raio-X) de tórax
Radiografia de coluna cervical
Radiografia de coluna torácica
Radiografia de coluna lombossacra
Radiografia de seios da face
Radiografia de crânio
Radiografia de abdome agudo
Radiografia de articulações e membros
Radiografia panorâmica odontológica
Escanometria de membros inferiores
Densitometria óssea (coluna e fêmur)
Mamografia digital bilateral
Tomografia computadorizada de crânio
Tomografia computadorizada de seios da face
Tomografia computadorizada de tórax
Tomografia computadorizada de abdome total e pelve
Tomografia computadorizada de coluna
Angiotomografia coronariana
Angiotomografia de aorta e vasos cerebrais
Ressonância magnética de crânio/encéfalo
Ressonância magnética de coluna (cervical, torácica, lombar)
Ressonância magnética de joelho
Ressonância magnética de ombro
Ressonância magnética de quadril
Ressonância magnética de abdome e pelve
Ressonância magnética de mama
Ressonância magnética multiparamétrica de próstata
Angiorressonância magnética
Colangiorressonância
''',
    'Medicina nuclear e cardiologia': '''
Cintilografia miocárdica
Cintilografia óssea
Cintilografia renal (DMSA / DTPA)
Cintilografia de tireoide
PET-CT oncológico
Eletrocardiograma (ECG)
Ecocardiograma transtorácico com Doppler
Ecocardiograma transesofágico
Ecocardiograma sob estresse
Teste ergométrico (teste de esteira)
Ergoespirometria (teste cardiopulmonar)
Holter 24 horas
Monitorização ambulatorial da pressão arterial (MAPA 24h)
Tilt test
Cateterismo cardíaco (cineangiocoronariografia)
Estudo eletrofisiológico
''',
    'Pneumologia, neurologia e sono': '''
Broncoscopia
Nasofibrolaringoscopia
Videolaringoscopia
Espirometria (prova de função pulmonar)
Polissonografia basal e com titulação de CPAP
Eletroencefalograma (EEG)
Eletroneuromiografia (ENMG)
Potencial evocado auditivo (BERA)
''',
    'Oftalmologia': '''
Mapeamento de retina
Tonometria ocular
Campimetria visual
Tomografia de coerência óptica (OCT)
Topografia de córnea (ceratoscopia)
Paquimetria ultrassônica
Microscopia especular de córnea
Retinografia
Gonioscopia
''',
    'Ginecologia, urologia e reprodução': '''
Preventivo ginecológico (Papanicolau / colpocitologia oncótica)
Colposcopia
Vulvoscopia
Histeroscopia diagnóstica
Histerossalpingografia
Espermograma
Toque retal (exame digital da próstata)
Urofluxometria
Estudo urodinâmico
Cistoscopia
''',
    'Dermatologia, biópsias e anatomia patológica': '''
Dermatoscopia digital
Mapeamento corporal total
Biópsia de pele
Biópsia de mama (core biopsy / mamotomia)
Biópsia de próstata
Punção aspirativa por agulha fina (PAAF) de tireoide
Exame anatomopatológico
Imuno-histoquímica
''',
    'Exames complementares e procedimentos': '''
Curva glicêmica (TOTG)
Índice HOMA-IR
Anti-tireoglobulina
Eletroforese de proteínas
Teste de Coombs indireto
Hepatite A (anti-HAV IgM e IgG)
Hepatite B (HBsAg, anti-HBs, anti-HBc)
Hepatite C (anti-HCV)
VDRL
FTA-ABS
Toxoplasmose (IgM e IgG)
Citomegalovírus (IgM e IgG)
Rubéola (IgM e IgG)
Dengue (NS1, IgM e IgG)
Chikungunya
Zika
Fator antinuclear (FAN)
Anti-CCP
Complemento C3 e C4
Imunoglobulinas (IgA, IgE, IgG, IgM)
Teste alérgico (Prick Test / IgE específica)
Ultrassonografia pélvica (suprapúbica e transvaginal)
Ultrassonografia obstétrica
Ultrassonografia morfológica
Ultrassonografia de mama e axilas
Ultrassonografia de próstata (via abdominal e transretal)
Ultrassonografia articular (ombro, joelho, tornozelo, punho, quadril)
Ultrassonografia de partes moles
Ultrassonografia Doppler de carótidas e vertebrais
Ultrassonografia Doppler venoso e arterial de membros inferiores e superiores
Ultrassonografia Doppler hepático e renal
Radiografia de coluna cervical
Radiografia de coluna torácica
Radiografia de coluna lombossacra
Radiografia de seios da face
Radiografia de crânio
Radiografia de abdome agudo
Radiografia de articulações e membros
Radiografia panorâmica odontológica
Escanometria de membros inferiores
Angiotomografia de aorta e vasos cerebrais
Ressonância magnética de coluna (cervical, torácica, lombar)
Ressonância magnética de joelho
Ressonância magnética de ombro
Ressonância magnética de quadril
Ressonância magnética de abdome e pelve
Ressonância magnética de mama
Angiorressonância magnética
Colangiorressonância
Cintilografia óssea
Cintilografia renal (DMSA / DTPA)
Cintilografia de tireoide
PET-CT oncológico
Ecocardiograma transesofágico
Ecocardiograma sob estresse
Ergoespirometria (teste cardiopulmonar)
Tilt test
Cateterismo cardíaco (cineangiocoronariografia)
Estudo eletrofisiológico
Broncoscopia
Nasofibrolaringoscopia
Videolaringoscopia
Polissonografia basal e com titulação de CPAP
Eletroencefalograma (EEG)
Eletroneuromiografia (ENMG)
Potencial evocado auditivo (BERA)
Audiometria tonal e vocal
Imitanciometria
Vectoeletronistagmografia
Mapeamento de retina
Tonometria ocular
Campimetria visual
Tomografia de coerência óptica (OCT)
Topografia de córnea (ceratoscopia)
Paquimetria ultrassônica
Microscopia especular de córnea
Retinografia
Gonioscopia
Preventivo ginecológico (Papanicolau / colpocitologia oncótica)
Colposcopia
Vulvoscopia
Histeroscopia diagnóstica
Histerossalpingografia
Espermograma
Urofluxometria
Estudo urodinâmico
Cistoscopia
Dermatoscopia digital
Mapeamento corporal total
Biópsia de pele
Biópsia de mama (core biopsy / mamotomia)
Biópsia de próstata
Punção aspirativa por agulha fina (PAAF) de tireoide
Mielograma
Biópsia de medula óssea
Exame anatomopatológico
Imuno-histoquímica
''',
  };

  static List<String> get categories => _groups.keys.toList(growable:false);
  static List<String> get all => _groups.values
      .expand((value)=>value.split('\n'))
      .map((value)=>value.trim())
      .where((value)=>value.isNotEmpty)
      .toSet().toList(growable:false);
  static List<String> examsIn(String category) =>
      (_groups[category]??'').split('\n').map((e)=>e.trim()).where((e)=>e.isNotEmpty).toList();
  static String categoryOf(String exam) {
    for(final entry in _groups.entries) {
      if(examsIn(entry.key).contains(exam)) return entry.key;
    }
    return 'Outros';
  }
}
