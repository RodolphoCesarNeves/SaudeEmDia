# Saúde em Dia

Aplicativo Android desenvolvido em **Flutter/Dart** para centralizar a organização da saúde pessoal e familiar: agenda, prevenção, estabelecimentos de saúde, favoritos, histórico de medicamentos, resultados de exames, suplementação e cópias de segurança.

> **Estado do projeto:** aplicação em evolução. Os dados são armazenados localmente no aparelho. As funcionalidades de busca dependem de serviços externos e da disponibilidade das respectivas bases. O aplicativo é um organizador de informações e lembretes; não realiza diagnóstico, não prescreve tratamentos e não substitui orientação profissional.

## Funcionalidades implementadas

### 1. Resumo / início
- Painel inicial com visão geral de consultas, exames e vacinas.
- Lista de próximos compromissos.
- Atalhos para as áreas principais do aplicativo.
- Atualização do resumo a partir dos registros locais.

### 2. Encontrar estabelecimentos de saúde
- Pesquisa de estabelecimentos cadastrados no **CNES**, com filtros por nome, município e UF.
- Exibição dos dados disponíveis do estabelecimento, como nome, endereço, cidade, UF e telefone.
- Ações para abrir o endereço e iniciar uma ligação quando houver telefone.
- Favoritar e desfavoritar estabelecimentos.
- Atalhos para consultar diretórios externos de profissionais e validar informações em fontes próprias.

**Limitações da fonte:** o CNES é uma base de estabelecimentos. O cadastro não comprova que uma unidade atende determinado convênio, que possui vaga ou que um profissional específico atende no local. A busca nominal de médicos, a validação automatizada de especialidades e a confirmação de planos dependem de integrações e fontes específicas; não devem ser presumidas a partir do cadastro CNES.

### 3. Agenda de consultas, exames e vacinas
- Cadastro, edição e exclusão de compromissos.
- Informações de título, tipo, médico/profissional, especialidade, local, data e horário.
- Estados do compromisso: agendado, realizado e não realizado.
- Lembretes locais opcionais, com solicitação de permissão no Android.
- Quando ativados, são programados avisos para um dia antes e para o dia do compromisso.
- A agenda mantém compatibilidade com registros antigos que não possuíam o campo de especialidade.
- Favoritar médico e especialidade diretamente no compromisso.

### 4. Favoritos
- Lista separada de estabelecimentos favoritos.
- Lista de médicos e especialidades favoritos, incluindo clínica/local quando informado.
- Remoção de favoritos pela própria tela.
- Identidade do favorito médico definida pela combinação **nome do médico + especialidade**.
- A inclusão pela Agenda é idempotente: favoritar novamente o mesmo par não cria uma réplica. A comparação ignora diferenças de maiúsculas/minúsculas e espaços nas extremidades.
- A leitura também normaliza duplicatas legadas encontradas nos dados salvos.

### 5. Prevenção e perfil de saúde
- Perfil com data de nascimento e cálculo automático da idade.
- Sexo e características relevantes para os protocolos, como presença de colo do útero e próstata.
- Registro opcional de histórico familiar e fatores de risco.
- Campos para histórico pessoal de câncer, local/estágio/ano, situação de tratamento, imunossupressão e intervalo de seguimento informado pela equipe assistente.
- Campos para alterações renais/ectasia, doença renal familiar e risco de câncer de pele.
- Dados de ceratocone, olho afetado, progressão documentada, alergia ocular, hábito de coçar os olhos e última avaliação.
- Registro de condições de saúde mental já diagnosticadas/informadas e intervalo de acompanhamento definido pelo profissional.
- Geração de lembretes preventivos por ano e perfil, com orientação e fonte de referência.
- Navegação entre anos, inclusão manual de exames/consultas/vacinas, edição, exclusão e atualização de status (pendente, realizada ou não realizada).
- Exclusões de itens gerados são registradas para evitar que reapareçam automaticamente na reconciliação.

**Nota clínica:** as regras são lembretes educativos, não prescrições. A indicação e periodicidade dependem de avaliação individual, sintomas, histórico, resultados prévios, órgãos presentes, riscos e diretrizes vigentes. As regras e fontes devem ser revisadas periodicamente por profissionais habilitados.

### 6. Histórico de medicamentos
- Cadastro e edição de registros de prescrições anteriores.
- Nome, apresentação, concentração, tipo (original, genérico, similar ou não informado), médico e especialidade.
- Data e hora da prescrição.
- Registro da quantidade por dose, unidade, vezes ao dia, duração, quantidade dispensada e orientações anotadas.
- Pesquisa por medicamento, queixa/condição, médico ou especialidade.
- Filtro por tipo de produto e exclusão de registros.

O módulo é um histórico de prescrições: não calcula doses e não orienta iniciar, suspender ou alterar medicamentos.

### 7. Resultados de exames e laudos PDF
- Cadastro de exames por categoria e tipo, com data/hora, queixa e especialidade solicitante.
- Anexar e manter o laudo PDF associado ao registro.
- Abrir e compartilhar o PDF pelo Android.
- Extração de texto nativo de PDFs e alternativa de OCR para documentos digitalizados/imagem.
- OCR com renderização de páginas do PDF e reconhecimento de texto em idioma latino pelo ML Kit.
- Parser de marcadores laboratoriais com aliases e normalização de valores, incluindo variações de nomenclatura e formatos decimais.
- Revisão do conteúdo extraído antes de salvar.
- Inclusão manual, edição e remoção de marcadores, valores, unidades e intervalos de referência.
- Consulta ao texto integral extraído.
- Pesquisa e filtros por tipo, especialidade, texto e período.
- Gráfico de evolução de um marcador ao longo do histórico, com seleção de tipo/marcador e datas.
- Legenda de cores para comparar valores do mesmo marcador no histórico. As cores representam posição relativa entre os valores registrados; **não** indicam normalidade, gravidade ou risco clínico.

**Importante:** OCR e extração automática podem cometer erros ou confundir marcadores. Conferir sempre nomes, valores, unidades e referências com o laudo original antes de salvar ou utilizar os dados.

### 8. Vitaminas e suplementação
- Perfil educativo sobre rotina e objetivos.
- Registro de gestação/amamentação, doença crônica ou alterações renais/hepáticas e uso contínuo de medicamentos.
- Conteúdo informativo sobre nutrientes e fatores que justificam avaliação.
- Perfil salvo localmente.

O módulo não prescreve produtos nem doses. Necessidades, exames, contraindicações e interações devem ser avaliados com médico ou nutricionista.

### 9. Backup, restauração e sincronização por arquivo
- Exportação de backup JSON versionado.
- Importação para restauração dos dados.
- Opção de sincronização/mesclagem com dados locais.
- Restauração substitui os dados locais após confirmação.
- Sincronização mescla registros por identificadores e preserva perfis locais existentes quando aplicável.
- O backup inclui os dados locais dos módulos e incorpora os laudos PDF em Base64 para permitir sua recuperação em outro aparelho.
- Após restauração, as telas são recarregadas.

A sincronização é manual por arquivo; não existe sincronização automática em nuvem nesta versão. O arquivo pode conter informações pessoais e de saúde: mantenha-o em local protegido e não o publique.

---

## Arquitetura do aplicativo

O projeto utiliza uma organização **feature-first**, separando inicialização, interface por funcionalidade, modelos de domínio e serviços de acesso a dados/integrações.

```text
lib/
├── main.dart
├── app.dart
├── domain/
│   ├── health_provider.dart
│   ├── exam_result_record.dart
│   ├── medication_record.dart
│   ├── preventive_profile.dart
│   └── preventive_record.dart
├── features/
│   ├── shell/
│   │   └── shell_page.dart
│   ├── home/
│   │   └── home_page.dart
│   ├── providers/
│   │   └── providers_page.dart
│   ├── agenda/
│   │   └── agenda_page.dart
│   ├── preventive/
│   │   └── preventive_page.dart
│   ├── favorites/
│   │   └── favorites_page.dart
│   ├── medications/
│   │   └── medication_history_page.dart
│   ├── exams/
│   │   └── exam_results_page.dart
│   ├── supplements/
│   │   └── supplements_page.dart
│   └── backup/
│       └── backup_page.dart
└── services/
    ├── cnes_service.dart
    ├── provider_favorites_store.dart
    ├── doctor_specialty_favorites_store.dart
    ├── appointment_notification_service.dart
    ├── preventive_repository.dart
    ├── preventive_rules.dart
    ├── medication_repository.dart
    ├── exam_result_parser.dart
    ├── exam_pdf_service.dart
    └── backup_service.dart

test/
└── ... testes unitários e de widgets ...

.github/
└── workflows/
    └── flutter-ci.yml
```

### Camadas e responsabilidades

| Camada | Responsabilidade |
|---|---|
| `main.dart` / `app.dart` | Inicialização do Flutter, inicialização dos lembretes e configuração global do tema. |
| `features/` | Telas, formulários, navegação e interação do usuário, organizados por módulo funcional. |
| `domain/` | Modelos e serialização dos dados principais do domínio. |
| `services/` | Persistência local, regras preventivas, parsing de laudos, backup e integrações externas. |
| `test/` | Testes unitários e testes de widgets para regras e fluxos da interface. |
| `.github/workflows/` | Automação de análise, testes e compilação Android via GitHub Actions. |

### Fluxo de inicialização e navegação

1. `main.dart` inicializa o binding do Flutter e o serviço de notificações.
2. `app.dart` configura o `MaterialApp`, tema Material 3 e a tela principal.
3. `ShellPage` mantém os módulos em uma navegação por abas usando `IndexedStack`.
4. Cada módulo chama os serviços/repositórios responsáveis por carregar e persistir seus dados.

### Persistência e integrações

- **Persistência atual:** `SharedPreferences`, com registros serializados em JSON e chaves específicas por módulo.
- **CNES:** chamadas HTTP à API de dados abertos do Ministério da Saúde; a resolução de município utiliza a API de localidades do IBGE.
- **PDF/OCR:** seleção de arquivos, armazenamento local de laudos, extração de texto e OCR com ML Kit.
- **Notificações:** notificações locais Android com agendamento por data/hora e fuso `America/Fortaleza`.
- **Backup:** JSON versionado, com anexos PDF codificados em Base64.
- **Estado/UI:** telas Flutter com gerenciamento de estado local por widgets StatefulWidget e atualização por `setState`.

**Não implementado nesta arquitetura atual:** banco relacional Drift/SQLite, backend Supabase, autenticação, sincronização automática em nuvem, criptografia específica dos registros locais ou controle multiusuário. Essas opções não devem ser consideradas recursos disponíveis até serem efetivamente integradas.

---

## Tecnologias e dependências principais

- Flutter / Dart.
- Material 3 para interface.
- SharedPreferences para persistência local.
- HTTP para consulta a serviços externos.
- API CNES / Ministério da Saúde e API de localidades do IBGE.
- `flutter_local_notifications` e `timezone` para lembretes.
- `file_picker`, `path_provider` e `open_filex` para arquivos.
- `read_pdf_text` e `pdfx` para leitura/renderização de PDF.
- Google ML Kit Text Recognition para OCR.
- `share_plus` para compartilhamento de laudos.

## Como executar

Requisitos: Flutter SDK compatível com o Dart indicado no `pubspec.yaml`, Android SDK e dispositivo/emulador Android configurado.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Gerar APK de release

```bash
flutter build apk --release
```

O APK padrão é gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Integração contínua

O workflow `.github/workflows/flutter-ci.yml` automatiza a preparação Android, resolução das dependências, análise estática, testes Flutter, compilação do APK release e publicação do APK como artefato do GitHub Actions quando as etapas anteriores são concluídas com sucesso.

## Testes

A suíte em `test/` cobre regras de domínio, parsing de resultados, telas e fluxos de interação. Os testes devem ser executados com `flutter test`; a análise estática com `flutter analyze`. A existência de um workflow não significa que uma execução específica passou: consulte o status mais recente do GitHub Actions.

## Fontes de dados e referências

- [CNES — Cadastro Nacional de Estabelecimentos de Saúde](https://dadosabertos.saude.gov.br/dataset/cnes-cadastro-nacional-de-estabelecimentos-de-saude)
- [API de Localidades do IBGE](https://servicodados.ibge.gov.br/api/docs/localidades)
- [CFM — Busca de médicos](https://sis.cfm.org.br/listamedicos/informacoes)
- [ANS — Dados abertos](https://www.gov.br/ans/pt-br/acesso-a-informacao/perfil-do-setor/dados-abertos-1)
- [Ministério da Saúde — Calendário Nacional de Vacinação](https://www.gov.br/saude/pt-br/vacinacao/calendario)

## Privacidade, segurança e limites de uso

- Os dados pessoais e de saúde são mantidos localmente no aparelho nesta versão.
- Os arquivos JSON de backup e os PDFs podem conter dados sensíveis; proteja o dispositivo e os arquivos exportados.
- Não há criptografia específica implementada para os registros locais nem autenticação/controle de acesso por usuário.
- A aplicação não substitui prontuário eletrônico, profissional de saúde, laboratório, clínica ou operadora de plano.
- Informações de convênio, disponibilidade de atendimento e qualificação profissional devem ser confirmadas diretamente nas fontes responsáveis.
- Conteúdo preventivo e de suplementação é informativo e precisa ser revisado diante de novas diretrizes.
- Antes de uso em produção, são necessários revisão clínica, avaliação de segurança, adequação à LGPD, política de retenção e proteção dos dados.

---

## Licença

Nenhuma licença de distribuição foi definida neste repositório até o momento.
