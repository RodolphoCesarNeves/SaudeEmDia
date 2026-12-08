# Saúde em Dia

Aplicativo Android Flutter para organização da saúde familiar, busca de estabelecimentos, agenda de consultas, exames e vacinação.

## Estado atual
MVP inicial. A busca de estabelecimentos é experimental e depende da validação do endpoint CNES. O cadastro CNES não comprova aceitação de convênio nem disponibilidade de agenda.

## Stack
Flutter, Dart, Riverpod, Drift/SQLite, Supabase (etapa posterior), integração CNES e notificações Android.

## Execução
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## APK
```bash
flutter build apk --release
```

## Fontes oficiais
- CNES: https://dadosabertos.saude.gov.br/dataset/cnes-cadastro-nacional-de-estabelecimentos-de-saude
- CFM: https://sis.cfm.org.br/listamedicos/informacoes
- ANS: https://www.gov.br/ans/pt-br/acesso-a-informacao/perfil-do-setor/dados-abertos-1

## Limitações e segurança
Os convênios devem ser confirmados por clínica ou operadora e exibidos com fonte e data de verificação. Não tratar ausência de informação como "não aceita". Protocolos preventivos precisam ser versionados e clinicamente revisados. Dados pessoais e de saúde exigem controles LGPD, criptografia e políticas de acesso antes de produção.


## Perfil preventivo e lembretes por ano (v0.2)
- Data de nascimento persistida localmente; idade calculada automaticamente.
- Sexo cadastrado e características relevantes (colo do útero/próstata) para evitar regras inadequadas.
- Fatores de risco familiares opcionais.
- Recomendações geradas por ano, com fonte/orientação, situação pendente/realizada/não realizada.
- Edição, exclusão e status dos registros; exclusões de recomendações geradas ficam registradas localmente.
- Agenda de consultas com persistência local, edição, exclusão e alteração de status.
- Os dados do perfil e dos registros são armazenados no aparelho via SharedPreferences nesta versão; ainda não há criptografia específica nem sincronização entre dispositivos.

## Cuidados clínicos adotados
As frequências fornecidas como exemplos não são todas recomendações universais. O app evita criar obrigação anual para hemograma, glicemia, colesterol, ECG, PSA, ultrassom ou endoscopia em pessoas assintomáticas. Os lembretes são prompts para conversar com a equipe de saúde e devem considerar sintomas, resultados anteriores, histórico familiar e fatores de risco.
- Rastreamento colorretal de risco padrão: FIT bienal entre 50 e 75 anos; FIT positivo requer investigação por colonoscopia. Pessoas com história familiar ou outros fatores de risco ficam fora da regra automática e precisam de avaliação individual.
- Colo do útero: DNA-HPV primário para pessoas com colo do útero entre 25 e 64 anos, intervalo de 5 anos após resultado negativo, conforme implantação local.
- Mama: rastreamento populacional SUS com mamografia bienal entre 50 e 74 anos; alto risco e sintomas seguem avaliação individual.
- Próstata: não criar PSA anual obrigatório; decisão compartilhada e individualizada.

Referências oficiais (revisar periodicamente):
- Nota Técnica Conjunta nº 399/2026 (FIT, elegibilidade 50–75 e periodicidade bienal): https://www.gov.br/saude/pt-br/centrais-de-conteudo/publicacoes/notas-tecnicas/2026/nota-tecnica-conjunta-no-399-2026-depros-saps-decan-saes-ms.pdf
- Diretrizes Brasileiras de Rastreamento Colorretal: https://www.gov.br/saude/pt-br/assuntos/pcdt/c/cancer-de-colon-e-reto.pdf/view
- DNA-HPV: https://www.gov.br/saude/pt-br/assuntos/pcdt/c/cancer-de-colo-do-utero-parte-i/view
- Mamografia: https://www.gov.br/inca/pt-br/assuntos/noticias/2025/ministerio-da-saude-padroniza-informacoes-para-acesso-ao-exame-de-mamografia-no-sus
- Próstata: https://www.gov.br/saude/pt-br/assuntos/pcdt/a/adenocarcinoma-prostata.pdf

## Limitações da versão
O calendário é um MVP educativo e não substitui protocolo validado por responsável clínico. Ainda não há coleta de datas/resultados prévios por exame para recalcular todos os intervalos individualmente, notificações locais ativas, banco cifrado, backend ou sincronização familiar. Antes de produção, requer revisão por profissional de saúde, testes clínicos/UX e adequação LGPD.


## Perfil clínico ampliado (dezembro/2026)

O perfil preventivo permite registrar ectasia/alteração estrutural renal, antecedente pessoal de câncer, câncer em familiar de primeiro grau e doença renal crônica familiar. Esses dados criam lembretes para revisão clínica individualizada; não determinam automaticamente exames ou periodicidades. Ectasia renal isolada não significa, por si só, doença renal crônica. A frequência deve considerar causa, sintomas, função renal, albuminúria, imagem e avaliação médica.

A tela Encontrar atendimento consulta estabelecimentos CNES, não uma lista nominal validada de médicos. A base CNES não confirma convênios particulares nem disponibilidade. A busca de profissionais por especialidade e filtro de planos permanece pendente de integração específica e validação da fonte de dados.


## Ceratocone, oncologia e vacinação

- Perfil pode registrar ceratocone, olho afetado, progressão documentada, alergia ocular, hábito de coçar os olhos e data da última avaliação. O calendário propõe intervalos de referência ajustados por idade e risco (3, 4, 6 ou 12 meses), que precisam ser confirmados pelo oftalmologista; não substituem topografia/tomografia nem decisão clínica.
- Para antecedente pessoal de câncer, o perfil registra sítio, estágio, ano do diagnóstico, tratamento atual, imunossupressão, última consulta e intervalo definido pela equipe. O app agenda consultas somente quando o intervalo foi informado como prescrito pela equipe assistente; não inventa exames específicos para cada tumor.
- O calendário vacinal cria lembretes por faixa etária; registra a última dose de COVID-19 e influenza; sugere conferência de COVID-19 a cada 6 meses para pessoas com 60 anos ou mais ou imunocomprometidas, e influenza anual para pessoas com 60 anos ou mais, conforme PNI 2026. Também alerta para revisão especializada durante tratamento oncológico/imunossupressão. Doses e reforços devem ser conferidos na carteira e no PNI; vacinas vivas podem ter contraindicações em imunossuprimidos. Registros individuais de dose podem ser adicionados como itens do tipo “Vacina”.

Fontes de referência: Calendário Nacional de Vacinação 2026 (Ministério da Saúde) e orientações do INCA para seguimento específico por tipo de câncer. As regras devem ser atualizadas quando houver nova versão oficial.
