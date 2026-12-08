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
