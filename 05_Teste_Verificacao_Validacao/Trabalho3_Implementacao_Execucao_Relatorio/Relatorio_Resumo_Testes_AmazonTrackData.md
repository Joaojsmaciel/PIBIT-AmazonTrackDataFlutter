# RELATÓRIO DE IMPLEMENTAÇÃO, EXECUÇÃO E RESUMO DE TESTES

## AmazonTrackData

**Identificador:** RRT-ATD-001  
**Versão:** 3.1  
**Data:** 6 de dezembro de 2026  
**Autor e responsável por QA:** João Gabriel da Silva Maciel  
**Instituição:** Universidade Federal do Amazonas — UFAM  
**Projeto:** PIBITI  
**Atividade:** Trabalho 3 — Implementação, execução e relatório de resumo de testes  
**Documentos de base:** Plano de Testes PT-ATD-001 (v1.8.3) e Especificação de Análise e Projeto de Testes EAPT-ATD-001 (v1.1, Trabalho 2)

---

## Controle do documento

### Histórico de revisões

| Data | Versão | Descrição | Autor |
|---|---:|---|---|
| 10/10/2026 | 1.0 | Emissão inicial: implementação da suíte, execução e resumo dos resultados | João Gabriel da Silva Maciel |
| 10/10/2026 | 1.1 | Campanha em dispositivo real (Moto G54 5G, Android 15) com o Firebase do projeto; inspeção do APK publicado; defeitos DEF-19 a DEF-24 | João Gabriel da Silva Maciel |
| 03/11/2026 | 2.0 | Suíte reimplementada na pasta `Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite` (a suíte anterior em `testes/` havia sido removida da cópia de trabalho); reexecução completa no computador; resultados da campanha em dispositivo de 10/10/2026 mantidos como registro | João Gabriel da Silva Maciel |
| 03/11/2026 | 3.0 | Correção dos defeitos DEF-01 a DEF-18 e DEF-21 a DEF-24 na branch `fix/aceite-v1.1`; regras de menor privilégio promovidas para `docs/`; suíte ampliada para 261 testes; reteste no computador (campanha C3) com 261 aprovados; nova seção 10 e parecer atualizado | João Gabriel da Silva Maciel |
| 06/12/2026 | 3.1 | Correção de localização dos arquivos: a documentação passou para a branch `documentacao` (pasta `05_Teste_Verificacao_Validacao/`) e a suíte em uso para `test/` na branch de código. Atualizados o Apêndice C e as seções 3.1 e 3.3; fontes do relatório e `ferramentas/` restauradas na branch `documentacao`. Resultados e parecer inalterados | João Gabriel da Silva Maciel |

### Aprovações

| Papel | Nome | Data | Assinatura |
|---|---|---|---|
| Responsável pelo produto/projeto | João Gabriel da Silva Maciel |  |  |
| Gerente de testes/QA | João Gabriel da Silva Maciel |  |  |
| Responsável acadêmico | Carlos Alberto da Costa Barata |  |  |

---

## 1. Resumo executivo

### 1.1 Situação atual (v3.0) — após as correções

Os defeitos encontrados nas campanhas C1 e C2 foram corrigidos na branch `fix/aceite-v1.1` e a suíte foi reexecutada no computador (**campanha C3, 03/11/2026**, seção 10). Resultado: **261 testes, 261 aprovados, 0 reprovados** — 234 em Flutter e 27 de regras de segurança no Firebase Emulator, agora avaliando as regras **vigentes** de `docs/`. Os 79 casos com teste no computador estão aprovados.

| Indicador | C2 (antes) | C3 (depois) | Meta do PT-ATD-001 |
|---|---|---|---|
| Testes automatizados no computador | 250: 219 aprovados, 31 reprovados | **261: 261 aprovados** | 100 % |
| Casos com teste no computador reprovados | 23 de 79 | **0 de 79** | 0 |
| Defeitos críticos/altos abertos | 1 crítico, 5 altos | **0 no código**; DEF-01, DEF-09 e DEF-12 só se encerram em produção após as ações da seção 10.4 | 0 |
| Regras Firebase vigentes | 10 de 18 aprovados | **27 de 27** | aprovadas |
| Análise estática de `lib/` | 0 erros, 6 avisos | 0 erros, 6 avisos (os mesmos, OBS-05) | sem erro bloqueador |

**Parecer v3.0: aceite condicionado.** No computador, todos os critérios automatizáveis passam a ser atendidos. O aceite formal da versão corrigida depende de cinco ações fora do código, listadas na seção 10.4: publicar as regras e preencher o índice de CPFs no projeto Firebase, gerar a chave de produção e assinar o APK, retestar em dispositivo os casos dos defeitos vistos no aparelho, executar ou justificar os 24 casos bloqueados e realizar a aceitação com usuários.

### 1.2 Campanhas anteriores (registro da v2.0)

A suíte de testes especificada no EAPT-ATD-001 (Trabalho 2) foi implementada e executada sobre a versão 1.0.0+1 do AmazonTrackData. Este relatório reúne duas campanhas:

1. **Campanha C2 — no computador, 03/11/2026 (esta versão).** A suíte foi reescrita na pasta do trabalho e executada por completo: **250 testes** — 232 em Flutter (unitários, de widget e de inspeção estática, incluindo os 105 testes herdados da disciplina de Gestão da Qualidade de Software) e 18 de regras de segurança no Firebase Emulator. Resultado: **219 aprovados e 31 reprovados (87,6 %)**, nenhum ignorado e nenhuma falha de ambiente. Os testes cobrem 79 dos 126 casos.
2. **Campanha C1 — em dispositivo real, 10/10/2026.** No Moto G54 5G (Android 15/API 35), com o Firebase do projeto (`fir-capdex`) e massa de teste dedicada, foram executadas sessões automatizadas do passageiro e do barqueiro, um teste offline de 60 min e a inspeção do APK publicado. Os resultados estão registrados na versão 1.1 deste relatório e foram mantidos aqui. A campanha não foi repetida porque não havia aparelho conectado em 03/11/2026, e os scripts e evidências brutas dessa campanha não estão mais na cópia de trabalho (seção 4.2).

**Todas as 31 falhas da campanha C2 correspondem a defeitos do produto já registrados** (DEF-01 a DEF-18). O conjunto de casos reprovados no computador é o mesmo de outubro: o código do produto (`lib/`, `android/` e regras em `docs/`) não mudou entre o commit avaliado em C1 (`c9f1978`) e o atual (`be91ddb`).

Somando as duas campanhas, **102 dos 126 casos** foram executados. Os 24 restantes dependem de participantes de aceitação, de emuladores de outras versões do Android ou de roteiros não autorizados (sessão de 2 h, rastreamento com tela bloqueada).

| Indicador | Resultado | Meta do PT-ATD-001 |
|---|---|---|
| Testes automatizados no computador (C2) | 250 (219 aprovados, 31 reprovados — 87,6 %) | — |
| Casos de teste executados (C1 + C2) | 102 de 126 (81,0 %) | 100 % |
| Casos aprovados (integral + parcial) | 73 de 102 executados (71,6 %) | ≥ 95 % |
| Casos críticos aprovados | 29 de 40 executados (72,5 %); 5 críticos bloqueados | 100 % |
| Requisitos exercitados por ao menos um caso executado | 100 de 112 (89,3 %) | 100 % |
| Defeitos registrados | 24 (1 crítico, 5 altos, 14 médios, 4 baixos); 18 reconfirmados em C2 | 0 crítico/alto aberto |
| Latência de atualização para o passageiro (C1, dispositivo) | p95 = 284 ms (n = 44) | p95 ≤ 10 s |
| Teste offline de 60 min (C1, dispositivo) | 715 pontos gravados sem rede; 100 % sincronizados, 0 duplicados; 1º envio 1,9 s após religar | 0 % de perda e duplicidade; início ≤ 30 s |
| Análise estática de `lib/` (C2) | 0 erros, 6 avisos, 63 informativos | sem erro bloqueador |
| Regras de menor privilégio propostas (C2) | 18 de 18 testes aprovados | — |

**Parecer da v2.0 (versão 1.0.0+1, antes das correções):** a versão 1.0.0+1 **não é recomendada para aceite**. O critério de saída "nenhum defeito crítico ou alto aberto" não é atendido. As regras do Firestore permitem que qualquer usuário autenticado leia o CPF de outro, edite embarcações alheias, leia conversas de terceiros e cancele viagens de outros barqueiros (DEF-01, reconfirmado em C2). Também seguem abertos: o CPF registrado em log (DEF-11), o build de release assinado com a chave de depuração (DEF-12), o cadastro de CPF duplicado (DEF-09), o login de conta inativa (DEF-10) e o indicador de pendentes que não reflete a fila real (DEF-04). Em dispositivo, o teste offline de 60 min terminou **sem perda nem duplicidade**. Uma proposta de regras de menor privilégio foi escrita e aprovada pelos mesmos 18 testes de regras (Apêndice B).

---

## 2. Identificação

### 2.1 Itens testados e configuração

| Item | Campanha C2 — computador (03/11/2026) | Campanha C1 — dispositivo (10/10/2026) |
|---|---|---|
| Aplicativo | AmazonTrackData 1.0.0+1 | AmazonTrackData 1.0.0+1 |
| Código | branch `main`, commit `be91ddb`; `lib/`, `android/` e `docs/*RULES.txt` idênticos ao commit `c9f1978` | branch `main`, commit `c9f1978` |
| Regras avaliadas | `docs/FIRESTORE_RULES.txt` e `docs/STORAGE_RULES.txt` (vigentes) e as regras propostas da suíte | — |
| Host | Windows 11 Home 10.0.26300, x64 | Windows 11 Home 10.0.26300, x64 |
| Flutter / Dart | 3.47.9 (stable) / 3.13.7 | 3.47.6 / 3.13.5 |
| Node.js / firebase-tools | 22.23.4 / 14.27.0 (local à suíte) | 24.16.0 / 13.35.1 |
| `@firebase/rules-unit-testing` / SDK `firebase` | 4.0.1 / 11.10.0 | — |
| Java | Temurin 21.0.13 | OpenJDK 17.0.19 |
| Emuladores | Cloud Firestore (porta 8080) e Cloud Storage (porta 9199), projeto `demo-atd` | — |
| Dispositivo Android | — (nenhum aparelho conectado) | Motorola moto g54 5G, Android 15 / API 35, fuso America/Boa_Vista (UTC−4) |
| Firebase real | — (nenhum acesso a projeto real) | projeto `fir-capdex`, contas `@teste.example` e documentos `qa-*`, removidos ao final |
| APK inspecionado | — | `website/public/downloads/amazon-track.apk`, SHA-256 `38369e8a…c402`, versão 1.0.0 (1), `minSdk` 24, `targetSdk` 36 |
| Executor | João Gabriel da Silva Maciel | João Gabriel da Silva Maciel |

### 2.2 Referências

PT-ATD-001 v1.8.3; EAPT-ATD-001 v1.1 (`../Trabalho2_Analise_e_Projeto_de_Testes`); Documento de Requisitos v1.8.3; IEEE 829-2008 (*Test Log*, *Test Incident Report* e *Test Summary Report*); GRAHAM, D. et al. *Foundations of Software Testing*, 2007.

---

## 3. Implementação da suíte de testes

### 3.1 Estrutura

Todos os caminhos são relativos à pasta `test/` da raiz do repositório (branch `fix/aceite-v1.1`), onde a suíte é mantida e executada pelo CI. A branch `documentacao` guarda em `05_Teste_Verificacao_Validacao/Trabalho3_Implementacao_Execucao_Relatorio/suite/` uma cópia de registro com a mesma estrutura. A cópia de registro difere apenas no caminho relativo de `docs/` em `firebase_rules/rules.test.mjs` e nas instruções do `README.md` (Apêndice C).

| Arquivo | Casos de teste | Testes | Técnica principal |
|---|---|---:|---|
| `gqs/validators/validators_test.dart` (herdado de GQS) | — | 39 | Partição |
| `gqs/models/*_test.dart` (6 arquivos herdados de GQS) | — | 66 | Serialização |
| `unit/validators_ct_test.dart` | CT-AUT-03, 08, 09, 10 | 20 | Partição e valor-limite |
| `unit/modelos_ct_test.dart` | CT-RAS-10, 12; CT-EMB-01, 08, 10; CT-HCH-02, 05..07; CT-AGE-01, 03, 05; CT-PAS-04 | 22 | Oráculo calculado |
| `unit/offline_sync_service_test.dart` | CT-OFF-01..11; CT-NF-05, 08 | 16 | Injeção de falhas, tabela de decisão |
| `unit/geofence_service_test.dart` | CT-GEO-01..09; CT-PAS-05; CT-UI-04 | 19 | Valor-limite, transição de estados |
| `unit/local_database_test.dart` | CT-RAS-03, 11; CT-OFF-02, 05, 07, 08; CT-NF-01, 06 | 9 | SQLite real (FFI), valor-limite |
| `unit/location_repository_test.dart` | CT-RAS-08; CT-HCH-01, 08, 09; CT-OFF-01, 04; CT-NF-10 | 8 | Dublê de Firestore |
| `unit/auth_repository_test.dart` | CT-AUT-01..07; CT-SEG-05 | 11 (9 até a v2.0) | Dublês de Auth e Firestore |
| `static/inspecao_configuracao_test.dart` | CT-SEG-01 (E), 03, 04, 11, 12; CT-EMB-06 (E); CT-COM-07, 08 | 8 | Inspeção automatizada |
| `widget/telas_test.dart` | CT-AUT-01, 03, 05, 08; CT-EMB-07; CT-UI-01, 03, 05 | 16 | Widget, diretrizes WCAG |
| `firebase_rules/rules.test.mjs` | CT-SEG-01, 02, 05..08; CT-AUT-03; CT-EMB-02, 04, 06; CT-HCH-01, 04, 10; CT-AGE-02, 04 | 27 (18 até a v2.0) | Tabela de decisão de autorização |
| **Total no computador** | **79 casos** | **261** (250 até a v2.0) | |

Arquivos de apoio: `helpers/test_env.dart` (ambiente de host) e `helpers/fakes.dart` (dublês de Firebase Auth, Firestore e GPS); `firebase_rules/firestore.rules.proposta` e `storage.rules.proposta` (regras de menor privilégio); `firebase_rules/firebase.json` e `package.json` (emulador e dependências).

Cada teste é nomeado com o identificador do caso (por exemplo, `CT-OFF-11 ponto salvo durante uma sincronização não é perdido`), o que permite consolidar o resultado por caso automaticamente (`resultados/consolidar_por_caso.mjs`). Os 105 testes herdados de GQS não têm identificador CT e entram apenas na contagem de testes, como regressão dos modelos e validadores.

### 3.2 Infraestrutura de teste

O aplicativo depende de serviços nativos que não existem fora do Android. Para executar a lógica real no host, foram criados os substitutos abaixo (`helpers/test_env.dart` e `helpers/fakes.dart`):

| Dependência | Substituto | Efeito |
|---|---|---|
| `sqflite` | `sqflite_common_ffi` (dependência de desenvolvimento no `pubspec.yaml`) | O `LocalDatabaseService` real grava em SQLite do host |
| `path_provider` | Canal simulado → diretório temporário exclusivo | Banco isolado por execução |
| `connectivity_plus` | Canal e fluxo de eventos simulados (`ConnectivityMock`) | Transições Wi-Fi/móvel/offline controladas pelo teste |
| `flutter_local_notifications` | Espião do canal (`NotificationSpy`) | Cada notificação exibida é registrada com título e texto |
| Firebase Auth / Firestore / Geolocator | Dublês em memória que implementam as interfaces dos *datasources* (`FakeAuthDatasource`, `FakeFirestoreDatasource`, `FakeGeolocatorDatasource`) | Repositórios reais exercitados sem rede, com falhas injetáveis (offline, timestamps rejeitados, metadados ausentes) |
| Firebase (regras) | Firebase Emulator Suite + `@firebase/rules-unit-testing` | Regras vigentes e propostas avaliadas sem tocar a produção |

Nenhum arquivo de `lib/` foi alterado para viabilizar os testes. As alterações de `lib/` da v3.0 são correções de defeitos (seção 10.1).

### 3.3 Como executar

Na raiz do repositório, branch `fix/aceite-v1.1` (PowerShell):

```
flutter pub get
flutter test test/gqs test/unit test/widget test/static --reporter expanded

cd test/firebase_rules
npm install
npm test                         # regras vigentes de docs/ (desde a v3.0, as de menor privilégio)
$env:RULES = "proposta"; npm test  # proposta original da v2.0 (Apêndice B), mantida como registro
```

Para consolidar o resultado por caso CT-*:

1. Gere o JSON do Flutter com `flutter test test/gqs test/unit test/widget test/static --reporter json > flutter_test_resultado.json`.
2. Copie o JUnit das regras (`test/firebase_rules/resultado-regras.xml`) com o nome `regras_vigente_junit.xml`.
3. Coloque os dois arquivos na pasta `resultados/` da branch `documentacao` e execute `node consolidar_por_caso.mjs` nessa pasta.

Requisitos: Flutter 3.47 ou superior, Node.js 20 ou superior e JDK 21 (exigido pelo `firebase-tools` 14). O passo a passo completo está em `test/README.md`.

Conferência da v3.1 (06/12/2026): `flutter test test/gqs test/unit test/widget test/static` na branch `fix/aceite-v1.1` (commit `9e128e4`): 234 testes, 234 aprovados. As regras não foram reexecutadas nesta conferência.

---

## 4. Execução

### 4.1 Registro de execução (resumo)

**Campanha C2 — computador, 03/11/2026**

| Etapa | Procedimento | Comando | Duração | Resultado | Evidência (`resultados/`) |
|---|---|---|---|---|---|
| 1 | PROC-03 | `flutter analyze lib` | 7 s | 0 erros, 6 avisos, 63 informativos | `flutter_analyze_lib.txt` |
| 2 | PROC-03 | `flutter analyze suite` | 9 s | 0 erros, 1 aviso (em teste herdado de GQS), 33 informativos | `flutter_analyze.txt` |
| 3 | PROC-01/03 | `flutter test suite/gqs suite/unit suite/widget suite/static` | 17 s | 232 testes: 209 aprovados, 23 reprovados, 0 ignorados | `flutter_test_resultado.json`, `flutter_test_saida.txt`, `resumo_flutter.txt` |
| 4 | PROC-02 | `npm test` (regras vigentes) | 2,5 s de testes (≈ 25 s com emuladores) | 18 testes: 10 aprovados, 8 reprovados | `regras_vigente_saida.txt`, `regras_vigente_junit.xml` |
| 5 | PROC-02 | `RULES=proposta npm test` | 2,3 s de testes | 18 testes: 18 aprovados | `regras_proposta_saida.txt`, `regras_proposta_junit.xml` |
| 6 | — | `node consolidar_por_caso.mjs` | < 1 s | 79 casos com teste no computador; 23 reprovados | `resumo_por_caso.json` |
| — | PROC-04 a PROC-13 | — | — | Não executados nesta campanha (sem aparelho conectado); resultados de C1 mantidos | — |

**Campanha C1 — dispositivo, 10/10/2026 (registro da versão 1.1)**

| Etapa | Procedimento | Execução | Duração | Resultado |
|---|---|---|---|---|
| 1 | PROC-04 | Testes de integração herdados de GQS, no aparelho | 2 min | 5 testes: 3 aprovados, 2 reprovados por falha do script (TDEF-01) |
| 2 | PROC-07/08 | Sessão do passageiro (celular) com simulador de barqueiro no PC | 12 min | 14 verificações: 11 aprovadas, 3 reprovadas; latência p95 284 ms |
| 3 | PROC-04/05/06 | Sessão do barqueiro com 60 min offline e conferência pelo PC | ≈ 3 h | ver seção 4.3 |
| 4 | PROC-09 | `apksigner`, `aapt` e busca de segredos no APK publicado | < 1 min | assinado com "CN=Android Debug"; sem segredos; `minSdk` 24 |
| — | PROC-10 a PROC-13 | — | — | Não executados (sessão de 2 h e emuladores não autorizados; sem participantes de aceitação) |

### 4.2 Variações em relação ao planejado

1. **Suíte anterior ausente.** A suíte da v1.1 (pasta `testes/`, com `unit_test`, `widget_test`, `firebase_rules`, `dispositivo` e `resultados`) foi removida da cópia de trabalho. Os 105 testes de GQS foram recuperados do commit `HEAD` (`git cat-file`) para `suite/gqs`. Os demais testes foram reescritos a partir das especificações do EAPT-ATD-001 e reexecutados. A contagem por arquivo difere da v1.1 (250 contra 267 testes) porque alguns casos foram agrupados em menos testes; os 79 casos cobertos são os mesmos.
2. **Campanha em dispositivo não repetida.** Em 03/11/2026 não havia aparelho nem `adb` disponível. Os resultados de C1 (seção 4.3 e níveis I/S da seção 5) foram mantidos como registrados na v1.1. As evidências brutas dessa campanha (`testes/resultados/dispositivo_*`, simulador `sim.mjs`) não estão mais no repositório. Os pontos de entrada `integration_test/barqueiro_test.dart` e `passageiro_test.dart` ainda existem, mas importam `../testes/...` e não compilam sem a pasta removida.
3. **Ferramental atualizado.** Flutter 3.47.9 e Node.js 22.23.4 portátil foram instalados para esta execução. O `firebase-tools` 14 exige Java 21, por isso foi usado o JDK Temurin 21.0.13 portátil, sem alterar o ambiente global.
4. **Análise estática em caminho com acentos.** O servidor de análise do Dart 3.13 falha ao receber caminhos com caracteres não ASCII ("Unexpected end of input" no protocolo LSP). A análise foi feita mapeando o repositório em uma unidade temporária (`subst T:`) e usando o nome curto da pasta. O `flutter test` não é afetado.
5. **Pasta `website/`.** Ela estava ausente da cópia de trabalho no início desta campanha e foi restaurada (idêntica ao commit) antes da execução final. Por isso CT-COM-07 e CT-COM-08 foram executados (parte E) e aprovados.
6. **Caminho de produção do rastreamento.** O isolate de background (`background_tracking_service.dart`) grava e sincroniza pontos por funções privadas que replicam a lógica do `LocalDatabaseService`, e essas funções não são acessíveis a testes de unidade. Por isso os casos CT-OFF foram executados sobre `LocalDatabaseService`, `LocationRepository` e `OfflineSyncService`. A confirmação no caminho real veio do teste offline de 60 min em C1 (CT-OFF-12).
7. **Medições de desempenho em host.** CT-NF-01 mediu o processamento local no computador de desenvolvimento (p95 = 3,1 ms). É um indicativo e não substitui a medição no dispositivo de referência. O caso CT-NF-06 (5.000 pontos) usa tempo-limite de 3 min. O tempo de inserção medido (≈ 12,3 s) não faz parte do critério do caso.
8. **Variações de C1** (detalhadas na v1.1): permissões concedidas por `adb` para contornar o diálogo antes do `runApp` (OBS-08); execuções com o celular em uso descartadas; latência calculada só com os 44 valores da execução válida; sessão do barqueiro concluída pelo PC com `adb` após o teste de interface congelar na janela offline.

### 4.3 Execução em dispositivo (campanha C1, 10/10/2026)

Resultados registrados na v1.1 e mantidos sem alteração.

**Ambiente:** Moto G54 5G, Android 15/API 35, conectado por USB; app instalado pelo `flutter test` (build debug) a cada sessão; Firebase `fir-capdex` com as contas `qa.barqueiro@teste.example` e `qa.passageiro@teste.example` e os documentos `qa-*` criados pelo simulador `sim.mjs setup`. Relógio do celular 867 ms à frente do PC (mediana de 5 medições), descontado nas latências.

**Sessão do passageiro (PROC-07/PROC-08).** O celular faz o papel do passageiro; no PC, `sim.mjs trip` faz o papel do barqueiro e grava uma posição a cada 3 s — espera a 5 km, aproximação de 2,4 km até 100 m do Pier Urbano de Itacoatiara, 200 s atracado e saída até 2 km. A velocidade gravada codifica o número da atualização, o que permite medir quando cada valor aparece na tela do celular. Notificações foram capturadas por `dumpsys notification` e a rede do celular foi desligada por 60 s durante a atracação.

**Sessão do barqueiro (PROC-04/05/06).** O celular faz o papel do barqueiro: lista e desativa embarcação, consulta e cria agenda, inicia uma viagem real com rota personalizada, fica 60 min sem Wi-Fi e sem dados (desligados por `adb`) com o app em primeiro plano, religa a rede, espera a fila esvaziar, encerra a viagem e compara ponto a ponto o SQLite do aparelho com o Firestore.

| Caso | Resultado | Evidência observada |
|---|---|---|
| CT-AUT-01 | Aprovado | Cadastro de passageiro pela interface com o Firebase real: "Cadastro realizado com sucesso!" em 2,7 s |
| CT-AUT-02 | Aprovado | Cadastro de barqueiro pela interface em 2,0 s |
| CT-AUT-04 | Aprovado | Login do passageiro QA → área do passageiro em 4,1 s |
| CT-AUT-05 | Reprovado | Acesso negado, mas a mensagem exibida é "Failure(message: The supplied auth credential is incorrect, malformed or has expired., code: invalid-credential)" — técnica e em inglês (DEF-13) |
| CT-AUT-12 | Reprovado | Nome, e-mail e tipo exibidos; sem senha ou token; CPF exibido completo (111.444.777-35) (DEF-19) |
| CT-AGE-06 | Aprovado | Calendário do passageiro mostra só a agenda futura ativa; cancelada e passada não aparecem |
| CT-AGE-03 | Aprovado | Calendário do barqueiro com os chips "Agendada", "Cancelada" e "Realizada" |
| CT-AGE-08 | Aprovado | Agenda às 23:30 locais (UTC−4) exibida como "11/10/2026 – 23:30" |
| CT-AGE-01 | Reprovado | O formulário de agendamento não possui campo de chegada estimada (DEF-22) |
| CT-AGE-07 | Reprovado | Agenda com −5 vagas foi aceita: "Viagem agendada com sucesso!" (DEF-23) |
| CT-EMB-03 | Aprovado | "Minhas Embarcações" mostra as duas ativas e oculta a inativa |
| CT-EMB-09 | Reprovado | Após "Deletar", o documento ficou com `isActive=false`, mas a embarcação continuou na lista por mais de 10 s, em duas execuções (DEF-21) |
| CT-RAS-01 | Aprovado | Rastreamento ativo em 3,5 s com notificação persistente e `tripId` criado; a confirmação "Rastreamento iniciado" não aparece por causa do DEF-24 |
| CT-EMB-05 | Aprovado | `tripMeta` gravado com embarcação, partida, chegada e duração digitadas |
| CT-PAS-01 | Aprovado | Lista "Todos" com as embarcações QA ativas; a inativa não aparece |
| CT-PAS-06 | Aprovado | Filtro "Em viagem" lista o barco simulado e omite o barco parado |
| CT-PAS-02 / CT-NF-02 | Aprovado (ressalva) | Do fim da gravação no Firestore até o novo valor na tela: p50 124 ms, p95 284 ms, máx. 362 ms (n = 44; ressalva da seção 4.2, item 7c) |
| CT-PAS-04 | Aprovado | Velocidade, horário de chegada, tempo restante e distância exibidos e atualizados (ex.: "25.4 km/h · 5 min · 2.4 km"); separador decimal en-US (DEF-18) |
| CT-PAS-07 | Aprovado | 60 s sem rede durante o acompanhamento, sem exceção nem encerramento; atualizações retomadas após religar |
| CT-PAS-03 | Reprovado | Posição com 5 min de atraso some da lista "Em viagem" sem nenhum aviso de desatualização (DEF-20) |
| CT-PAS-08 | Aprovado | "Deixou de acompanhar" exibido; metadados da viagem intactos no backend |
| CT-HCH-03 | Aprovado | Mensagem do passageiro exibida uma vez; resposta do barqueiro (PC) recebida em segundos |
| CT-GEO-02 | Aprovado | Notificação do sistema "Aproximando-se do Porto — Embarcação próxima ao Pier Urbano de Itacoatiara" |
| CT-GEO-03 | Reprovado | Nenhuma notificação de atracação, embora a embarcação tenha permanecido 200 s a 100 m do porto (DEF-05) |
| CT-SEG-03 | Reprovado | O aparelho emitiu no log `[signUp] Salvando no Firestore: {… cpf: 39053344705 …}` durante o cadastro (DEF-11) |
| CT-SEG-04 | Aprovado | APK publicado sem chave privada nem conta de serviço; só configuração de cliente |
| CT-SEG-11 | Reprovado | APK publicado no site assinado com o certificado "C=US, O=Android, CN=Android Debug" (DEF-12) |
| CT-COM-04 | Aprovado | App instalado e executado no Android 15 real nas duas sessões (login, mapa, listas, viagem, chat) |
| CT-UI-02 | Reprovado | Com 23 pontos pendentes no SQLite após 2 min offline, o indicador do mapa continuava vazio (DEF-04) |
| CT-OFF-12 | Aprovado | 60 min sem rede (15:13:34–16:13:38): 715 pontos gravados no SQLite e os mesmos 715 no Firestore após a religação; 0 locais ausentes no backend, 0 remotos sem correspondente local, 0 pendentes, 909 documentos com 909 timestamps únicos; intervalo mediano 5,04 s, maior 12,7 s |
| CT-NF-05 | Aprovado | Primeiro ponto da janela offline no Firestore 1,9 s após religar a rede; fila de ~715 pontos esvaziada em cerca de 12 min (≈ 1 ponto/s) |
| CT-RAS-07 | Aprovado | Após `am force-stop` do processo e nova abertura, o app restaurou a viagem: botão "Parar", mesmo `tripId`, `bg_active=true` e captura retomada em segundos, sem viagem duplicada |
| CT-RAS-06 | Aprovado parcial | Com o app em segundo plano por mais de 2 h (celular na tela inicial e em outros apps), a notificação persistente permaneceu e os pontos continuaram a cada ≈ 5 s; tela bloqueada não foi avaliada |
| CT-RAS-05 | Aprovado | "Parar" → tela volta a "Iniciar", `bg_active=false`, posição ao vivo `active=false`, nenhum ponto gravado após o toque e 0 pendentes. O primeiro toque, logo após a restauração, não teve efeito (OBS-09) |
| CT-SEG-09 | Aprovado | Após "Desconectar", o app mostra a tela de login; "voltar" fecha o app em vez de retornar à área logada |
| CT-UI-02 (complemento) | Reprovado | Durante a janela offline os pendentes chegaram a 83 no primeiro registro do teste (15:20) e a 204 na leitura direta do SQLite (15:30), e o indicador continuou vazio (DEF-04) |

**Achado da execução:** a pendência P-02 do plano foi resolvida — o `minSdk` efetivo gerado pelo Flutter é **24** (lido do APK).

---

## 5. Resultados por caso de teste

**Origem dos resultados:** níveis U, W, R e E — campanha C2 (03/11/2026); níveis I e S — campanha C1 (10/10/2026). Os arquivos de evidência de C1 são citados pelo nome original e não estão mais no repositório.

**Estados:** **Aprovado** — todos os testes do caso passaram no nível projetado; **Aprovado parcial** — os testes executados passaram, mas parte do caso (em dispositivo, Firebase de teste, com usuários ou no emulador) está pendente; **Reprovado** — ao menos um teste do caso falhou; **Bloqueado** — não executado por falta de ambiente.

| Estado | Casos | % do total |
|---|---:|---:|
| Aprovado | 54 | 42,9 % |
| Aprovado parcial | 19 | 15,1 % |
| Reprovado | 29 | 23,0 % |
| Bloqueado | 24 | 19,0 % |
| **Total** | **126** | **100 %** |

| Caso | Objetivo | Estado | Nível executado | Evidência | Defeito |
|---|---|---|---|---|---|
| CT-AUT-01 | Cadastrar passageiro com dados válidos | Aprovado | I, U, W | auth_repository_test.dart, telas_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-02 | Cadastrar barqueiro com dados válidos | Aprovado | I, U, W | auth_repository_test.dart, telas_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-03 | Bloquear CPF inválido ou repetido | Reprovado | U, W | auth_repository_test.dart, telas_test.dart, validators_ct_test.dart | DEF-09 |
| CT-AUT-04 | Login válido carrega o perfil correto | Aprovado | I, U | auth_repository_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-05 | Login inválido e sessão expirada não concedem acesso nem vazam informação | Reprovado | I, U, W | auth_repository_test.dart, telas_test.dart, passageiro_dispositivo_test.dart | DEF-13 |
| CT-AUT-06 | Logout encerra a sessão | Aprovado parcial | U | auth_repository_test.dart | — |
| CT-AUT-07 | Sessão persistida ao reabrir o app | Aprovado parcial | U | auth_repository_test.dart | — |
| CT-AUT-08 | Validar senha e confirmação nos limites | Aprovado | U, W | telas_test.dart, validators_ct_test.dart | — |
| CT-AUT-09 | Validar nome com dois termos | Aprovado | U | validators_ct_test.dart | — |
| CT-AUT-10 | Validar formato de e-mail | Aprovado | U | validators_ct_test.dart | — |
| CT-AUT-11 | Login com Google | Bloqueado | — | — | — |
| CT-AUT-12 | Consultar perfil sem expor credenciais | Reprovado | S | passageiro_dispositivo_test.dart | DEF-19 |
| CT-EMB-01 | Cadastrar embarcação válida vinculada ao dono | Aprovado parcial | U | modelos_ct_test.dart | — |
| CT-EMB-02 | Impedir que outro UID edite a embarcação | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-EMB-03 | Listar somente as embarcações ativas do barqueiro | Aprovado | I | barqueiro_dispositivo_test.dart | — |
| CT-EMB-04 | Editar a própria embarcação | Aprovado parcial | R | rules.test.mjs | — |
| CT-EMB-05 | Cadastrar e selecionar rota válida para a viagem | Aprovado | I | barqueiro_dispositivo_test.dart | — |
| CT-EMB-06 | Enviar ou substituir foto da embarcação | Reprovado | R, E | rules.test.mjs, inspecao_configuracao_test.dart | DEF-02 |
| CT-EMB-07 | Rejeitar capacidade e campos inválidos no formulário | Reprovado | W | telas_test.dart | DEF-17 |
| CT-EMB-08 | Consultar rota com origem, destino e paradas | Aprovado parcial | U | modelos_ct_test.dart | — |
| CT-EMB-09 | Desativar embarcação sem apagar histórico | Reprovado | I | barqueiro_dispositivo_test.dart | DEF-21 |
| CT-EMB-10 | Documentos incompletos não geram IDs nulos | Aprovado | U | modelos_ct_test.dart | — |
| CT-RAS-01 | Conceder localização e iniciar viagem | Aprovado | S | barqueiro_dispositivo_test.dart | DEF-24 |
| CT-RAS-02 | Negar ou revogar localização | Bloqueado | — | — | — |
| CT-RAS-03 | Capturar ponto GPS válido | Aprovado parcial | U | local_database_test.dart, modelos_ct_test.dart | — |
| CT-RAS-04 | Impedir segunda viagem simultânea | Bloqueado | — | — | — |
| CT-RAS-05 | Encerrar viagem | Aprovado | S | adb (uiautomator), dispositivo_parar.log | — |
| CT-RAS-06 | Manter captura minimizado e com tela bloqueada | Aprovado parcial | S | dispositivo_foco_barqueiro.log, SQLite | — |
| CT-RAS-07 | Restaurar sessão ativa | Aprovado | S | adb (force-stop, SharedPreferences, SQLite) | — |
| CT-RAS-08 | Gerar resumo consistente | Aprovado | U | location_repository_test.dart | — |
| CT-RAS-09 | Exibir posição e trilha no mapa sem bloquear a UI | Bloqueado | — | — | — |
| CT-RAS-10 | Suavizar velocidade com filtro de Kalman | Aprovado | U | modelos_ct_test.dart | — |
| CT-RAS-11 | Rejeitar ou marcar leituras inválidas | Reprovado | U | local_database_test.dart | DEF-07 |
| CT-RAS-12 | Preservar vínculo do ponto com a embarcação | Reprovado | U | modelos_ct_test.dart | DEF-08 |
| CT-OFF-01 | Armazenar pontos sem internet | Aprovado parcial | U | location_repository_test.dart, offline_sync_service_test.dart | — |
| CT-OFF-02 | Recuperar fila após reinício | Aprovado parcial | U | local_database_test.dart, offline_sync_service_test.dart | — |
| CT-OFF-03 | Iniciar sincronização ao reconectar | Aprovado parcial | U | offline_sync_service_test.dart | — |
| CT-OFF-04 | Falha parcial no lote | Aprovado | U | location_repository_test.dart, offline_sync_service_test.dart | — |
| CT-OFF-05 | Não duplicar o mesmo ponto | Aprovado parcial | U | local_database_test.dart, offline_sync_service_test.dart | — |
| CT-OFF-06 | Alternar Wi-Fi/móvel/offline | Aprovado parcial | U | offline_sync_service_test.dart | — |
| CT-OFF-07 | Processar em ordem FIFO | Aprovado | U | local_database_test.dart, offline_sync_service_test.dart | — |
| CT-OFF-08 | Respeitar lote de 50 por ciclo | Aprovado | U | offline_sync_service_test.dart | — |
| CT-OFF-09 | Indicador de pendentes corresponde à fila | Reprovado | U | offline_sync_service_test.dart | DEF-04 |
| CT-OFF-10 | Exceção no envio não bloqueia a fila | Aprovado | U | offline_sync_service_test.dart | — |
| CT-OFF-11 | Não perder ponto capturado durante sincronização | Reprovado | U | offline_sync_service_test.dart | DEF-03 |
| CT-OFF-12 | Teste offline controlado de 60 min | Aprovado | S | barqueiro_dispositivo_test.dart, dispositivo_comparacao_offline.json, dispositivo_remoto_trip.json | — |
| CT-GEO-01 | Classificar posição por distância | Aprovado | U | geofence_service_test.dart | — |
| CT-GEO-02 | Cruzar raio de aproximação | Aprovado | S, U | geofence_service_test.dart, passageiro_dispositivo_test.dart | — |
| CT-GEO-03 | Cruzar raio de atracação | Reprovado | S, U | geofence_service_test.dart, passageiro_dispositivo_test.dart | DEF-05 |
| CT-GEO-04 | Oscilar junto ao limite | Reprovado | U | geofence_service_test.dart | DEF-06 |
| CT-GEO-05 | ETA indisponível em baixa velocidade | Aprovado | U | geofence_service_test.dart | — |
| CT-GEO-06 | ETA dentro da tolerância e bem formatado | Aprovado | U | geofence_service_test.dart | — |
| CT-GEO-07 | Catálogo de 13 portos íntegro | Aprovado | U | geofence_service_test.dart | — |
| CT-GEO-08 | Sem acompanhamento não há notificação | Aprovado | U | geofence_service_test.dart | — |
| CT-GEO-09 | Notificar saída do porto | Reprovado | U | geofence_service_test.dart | DEF-05 |
| CT-GEO-10 | Permissão de notificação negada | Bloqueado | — | — | — |
| CT-PAS-01 | Listar e selecionar embarcação ativa | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-PAS-02 | Receber nova posição dentro do limite | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-PAS-03 | Sinalizar posição antiga | Reprovado | S | passageiro_dispositivo_test.dart | DEF-20 |
| CT-PAS-04 | Apresentar ETA, velocidade, progresso e distância | Aprovado | S, U | modelos_ct_test.dart, passageiro_dispositivo_test.dart | — |
| CT-PAS-05 | Ativar e desativar alertas | Aprovado | U | geofence_service_test.dart | — |
| CT-PAS-06 | Nenhuma viagem ativa | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-PAS-07 | Perda de conexão durante acompanhamento | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-PAS-08 | Encerrar acompanhamento sem alterar a viagem | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-HCH-01 | Consultar histórico ordenado | Aprovado parcial | U | location_repository_test.dart | — |
| CT-HCH-02 | Visualizar dados da viagem | Aprovado parcial | U | modelos_ct_test.dart | — |
| CT-HCH-03 | Enviar mensagem | Aprovado | I | passageiro_dispositivo_test.dart | — |
| CT-HCH-04 | Impedir terceiro na conversa | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-HCH-05 | Gerar ID de conversa determinístico | Aprovado | U | modelos_ct_test.dart | — |
| CT-HCH-06 | Montar lista de conversas | Aprovado | U | modelos_ct_test.dart | — |
| CT-HCH-07 | Registrar campos obrigatórios da mensagem | Aprovado | U | modelos_ct_test.dart | — |
| CT-HCH-08 | Ignorar pontos sem viagem | Aprovado | U | location_repository_test.dart | — |
| CT-HCH-09 | Tolerar metadados ausentes | Aprovado | U | location_repository_test.dart | — |
| CT-HCH-10 | Impedir escrita no histórico de outro usuário | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-AGE-01 | Agendar viagem válida | Reprovado | S, U | modelos_ct_test.dart, barqueiro_dispositivo_test.dart | DEF-22 |
| CT-AGE-02 | Impedir terceiro de cancelar | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-AGE-03 | Classificar futura, passada e cancelada | Aprovado | S, U | modelos_ct_test.dart, barqueiro_dispositivo_test.dart | — |
| CT-AGE-04 | Cancelar a própria agenda preservando registro | Aprovado parcial | R | rules.test.mjs | — |
| CT-AGE-05 | Serializar agenda com padrões seguros | Aprovado | U | modelos_ct_test.dart | — |
| CT-AGE-06 | Consulta de futuras exclui canceladas | Aprovado | I | passageiro_dispositivo_test.dart | — |
| CT-AGE-07 | Validar formulário de agendamento | Reprovado | S | barqueiro_dispositivo_test.dart | DEF-23 |
| CT-AGE-08 | Exibir na data correta (fuso America/Manaus) | Aprovado | S | barqueiro_dispositivo_test.dart | — |
| CT-SEG-01 | Impedir leitura/escrita de dados privados de outro usuário | Reprovado | R, E | rules.test.mjs, inspecao_configuracao_test.dart | DEF-01 |
| CT-SEG-02 | Impedir acesso não autenticado | Aprovado | R | rules.test.mjs | — |
| CT-SEG-03 | Logs sem token, senha, CPF ou coordenadas | Reprovado | E, S | inspecao_configuracao_test.dart, passageiro_dispositivo_test.dart | DEF-11 |
| CT-SEG-04 | APK sem chave administrativa ou segredo | Aprovado | E | inspecao_configuracao_test.dart, dispositivo_inspecao_apk.txt | — |
| CT-SEG-05 | Usuário inativo não inicia sessão protegida | Reprovado | U | auth_repository_test.dart | DEF-10 |
| CT-SEG-06 | Impedir substituição de foto por terceiro | Aprovado | R | rules.test.mjs | — |
| CT-SEG-07 | Negar gravação fora dos caminhos permitidos | Aprovado | R | rules.test.mjs | — |
| CT-SEG-08 | Impedir alteração de `userType`/`isActive` alheio | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-SEG-09 | Rota protegida inacessível após logout | Aprovado | S | adb (uiautomator) | — |
| CT-SEG-10 | Informar finalidade da localização | Bloqueado | — | — | — |
| CT-SEG-11 | Release não assinado com chave de depuração | Reprovado | E | inspecao_configuracao_test.dart, dispositivo_inspecao_apk.txt | DEF-12 |
| CT-SEG-12 | Transporte somente por TLS | Aprovado | E | inspecao_configuracao_test.dart | — |
| CT-UI-01 | Erro identifica o campo e orienta | Aprovado | W | telas_test.dart | — |
| CT-UI-02 | Estados online/offline, rastreando e pendente distinguíveis | Reprovado | S | barqueiro_dispositivo_test.dart | DEF-04 |
| CT-UI-03 | Rótulos semânticos, alvos e contraste | Reprovado | W | telas_test.dart | DEF-14, DEF-15 |
| CT-UI-04 | Textos e unidades em pt-BR | Reprovado | U | geofence_service_test.dart | DEF-18 |
| CT-UI-05 | Tela compacta com fonte ampliada | Reprovado | W | telas_test.dart | DEF-16 |
| CT-UI-06 | Eficácia das tarefas essenciais | Bloqueado | — | — | — |
| CT-UI-07 | Satisfação (SUS) | Bloqueado | — | — | — |
| CT-UI-08 | Navegação com TalkBack | Bloqueado | — | — | — |
| CT-NF-01 | Processamento local do ponto GPS | Aprovado parcial | U | local_database_test.dart | — |
| CT-NF-02 | Atualização para o passageiro | Aprovado | S | passageiro_dispositivo_test.dart | — |
| CT-NF-03 | Sessão contínua de 2 h | Bloqueado | — | — | — |
| CT-NF-04 | Inicialização utilizável | Bloqueado | — | — | — |
| CT-NF-05 | Início do sync após reconexão | Aprovado | S, U | offline_sync_service_test.dart, dispositivo_sync_observado.jsonl | — |
| CT-NF-06 | Fila volumosa | Aprovado | U | local_database_test.dart | — |
| CT-NF-07 | Carga do backend | Bloqueado | — | — | — |
| CT-NF-08 | Alternância rápida de conectividade | Aprovado | U | offline_sync_service_test.dart | — |
| CT-NF-09 | Memória e bateria em 2 h | Bloqueado | — | — | — |
| CT-NF-10 | Backend indisponível gera estado degradado | Aprovado parcial | U | location_repository_test.dart | — |
| CT-COM-01 | Executar em Android API 30 | Bloqueado | — | — | — |
| CT-COM-02 | Executar em Android API 33 | Bloqueado | — | — | — |
| CT-COM-03 | Executar em Android API 34 | Bloqueado | — | — | — |
| CT-COM-04 | Executar em Android API 35 real | Aprovado | S | passageiro_dispositivo_test.dart, barqueiro_dispositivo_test.dart | — |
| CT-COM-05 | Executar no `minSdk` resolvido | Bloqueado | — | — | — |
| CT-COM-06 | Atualizar versão assinada | Bloqueado | — | — | — |
| CT-COM-07 | Página web legível em desktop e móvel | Aprovado parcial | E | inspecao_configuracao_test.dart | — |
| CT-COM-08 | Download do APK versionado | Aprovado parcial | E | inspecao_configuracao_test.dart | — |
| CT-UAT-01 | Jornada completa do barqueiro | Bloqueado | — | — | — |
| CT-UAT-02 | Jornada completa do passageiro | Bloqueado | — | — | — |
| CT-UAT-03 | Operar com perda e restauração de conexão | Bloqueado | — | — | — |
| CT-UAT-04 | Receber alerta de porto | Bloqueado | — | — | — |
| CT-UAT-05 | Trocar mensagens | Bloqueado | — | — | — |
| CT-UAT-06 | Responder SUS | Bloqueado | — | — | — |

### 5.1 Casos bloqueados por causa

| Causa | Casos |
|---|---|
| Roteiros não autorizados nesta iteração (negar/revogar permissão, segunda viagem, mapa por 5 min, sessão de 2 h, inicialização a frio) | CT-RAS-02, 04, 09; CT-NF-03, 04, 09 |
| Emuladores de outras versões do Android (não autorizados) e `minSdk` 24 | CT-COM-01, 02, 03, 05, 06 |
| Interação humana no aparelho (Google Sign-In, TalkBack, permissão de notificação negada, aviso de localização) | CT-AUT-11; CT-UI-08; CT-GEO-10; CT-SEG-10 |
| Participantes de aceitação | CT-UI-06, 07; CT-UAT-01..06 |
| Não implementado (prioridade baixa) | CT-NF-07 (carga no emulador) |

---

## 6. Defeitos encontrados

Severidade conforme a seção 12.2 do PT-ATD-001. Esta seção registra os defeitos como encontrados (estado **Novo**). DEF-01 a DEF-18 foram reconfirmados na campanha C2 (03/11/2026) pelos mesmos casos; DEF-19 a DEF-24 foram observados apenas em dispositivo (C1). **O estado atual de cada defeito, após as correções da v3.0, está na seção 10.1.**

### 6.1 Resumo

| ID | Título | Severidade | Casos | Requisitos |
|---|---|---|---|---|
| DEF-01 | Regras Firestore permitem acesso horizontal entre usuários | Crítica | CT-SEG-01, CT-SEG-08, CT-EMB-02, CT-HCH-04, CT-HCH-10, CT-AGE-02 | RNF-SEG-02, RNF-SEG-05, RN-05, RN-13 |
| DEF-02 | Upload de foto negado: app usa `boat_images/`, regra libera `imagens_embarcacoes/` | Média | CT-EMB-06 | RF-EMB-04, RI-03 |
| DEF-03 | Ponto salvo durante uma sincronização é sobrescrito na fila `OfflineSyncService` | Média (latente) | CT-OFF-11 | RNF-CON-01, RN-08 |
| DEF-04 | Indicador de pendentes do mapa lê uma fila que nunca é alimentada | Alta | CT-OFF-09 | RF-OFF-06, RNF-USA-05 |
| DEF-05 | Debounce único por porto suprime alertas de atracação e saída; saída anuncia "aproximando" | Média | CT-GEO-03, CT-GEO-09 | RF-GEO-03, RF-GEO-04 |
| DEF-06 | Estado de geofence alterna a cada leitura com ruído de ±5 m no limite | Média | CT-GEO-04 | RF-GEO-02 |
| DEF-07 | Coordenadas e precisão inválidas aceitas na fila local | Média | CT-RAS-11 | RD-02, RD-04 |
| DEF-08 | `LocationModel.copyWith` descarta `boatId`; igualdade ignora `boatId` | Baixa (latente) | CT-RAS-12 | RN-06, RD-01 |
| DEF-09 | Cadastro aceita CPF já usado por outra conta | Alta | CT-AUT-03 | UC-01, RN-02 |
| DEF-10 | Conta inativa (`isActive=false`) autentica normalmente | Alta | CT-SEG-05 | RN-14 |
| DEF-11 | Perfil completo com CPF registrado em log | Alta | CT-SEG-03 | RNF-SEG-03 |
| DEF-12 | Build release assinado com a chave de depuração | Alta | CT-SEG-11 | RNF-SEG-07 |
| DEF-13 | Erro de login exibe a estrutura interna `Failure(message: …, code: …)` | Média | CT-AUT-05 | RI-01, RNF-USA-03 |
| DEF-14 | Contraste de texto 4,22:1 abaixo do mínimo WCAG AA (4,5:1) | Média | CT-UI-03 | RNF-USA-04 |
| DEF-15 | Botão de mostrar/ocultar senha sem rótulo semântico | Média | CT-UI-03 | RNF-USA-04 |
| DEF-16 | Overflow de 182 px no cadastro em tela de 320 dp com fonte 1,5× | Média | CT-UI-05 | RNF-COM-02 |
| DEF-17 | Capacidade "abc" ou "-5" aceita no cadastro de embarcação | Média | CT-EMB-07 | RF-EMB-01 |
| DEF-18 | Números formatados com ponto decimal ("1.5 km", "12.6 km/h") | Baixa | CT-UI-04, CT-PAS-04 | RI-08 |
| DEF-19 | CPF exibido completo na tela de perfil (resultado esperado do EAPT: mascarado) | Baixa | CT-AUT-12 | RF-PER-01 |
| DEF-20 | Posição desatualizada é ocultada sem aviso ao passageiro | Baixa | CT-PAS-03 | RF-PAS-03, RN-15 |
| DEF-21 | Embarcação desativada continua na lista "Minhas Embarcações" | Média | CT-EMB-09 | RF-EMB-02 |
| DEF-22 | Formulário de agendamento sem campo de chegada estimada | Média | CT-AGE-01 | RF-AGE-01 |
| DEF-23 | Agendamento aceita número negativo de vagas | Média | CT-AGE-07 | RF-AGE-01 |
| DEF-24 | Diálogo de início de viagem usa `context` depois de fechado: confirmação nunca exibida e exceção lançada | Média | CT-RAS-01 | RF-RAS-02, RNF-USA-03 |

| Severidade | Quantidade |
|---|---:|
| Crítica | 1 |
| Alta | 5 |
| Média | 14 |
| Baixa | 4 |
| **Total** | **24** |

Defeitos confirmados também em dispositivo na v1.1: DEF-04, DEF-05, DEF-11, DEF-12 e DEF-13.

### 6.2 Relatórios de defeito

**DEF-01 — Regras Firestore permitem acesso horizontal entre usuários** · Crítica  
*Ambiente:* Firestore Emulator, regras `docs/FIRESTORE_RULES.txt`. *Casos:* CT-SEG-01, CT-SEG-08, CT-EMB-02, CT-HCH-04 (leitura e escrita), CT-HCH-10, CT-AGE-02.  
*Passos:* com os dados sintéticos da seção 8 do EAPT, o usuário autenticado C executa: `get users/A`; `update users/A {userType, isActive}`; `update boats/boat-a`; `get` e `set` em `chats/A_B/messages`; `set locations/A/tracks/…`; `update scheduledTrips/s1 {isCancelled: true}`.  
*Esperado:* todas as operações negadas. *Obtido:* todas permitidas ("Expected request to fail, but it succeeded").  
*Causa:* regra única `match /{document=**} { allow read, write: if request.auth != null; }`.  
*Correção sugerida:* regras por coleção (Apêndice B), aprovadas nos 18 testes.

**DEF-02 — Upload de foto negado pelo caminho divergente** · Média  
*Caso:* CT-EMB-06. *Passos:* o dono A envia `boat_images/boat-a.jpg` (caminho de `firebase_storage_datasource.dart:13`). *Esperado:* permitido. *Obtido:* `storage/unauthorized` — a regra só cobre `imagens_embarcacoes/**`. *Observação:* CT-SEG-06 (terceiro substitui foto) foi aprovado apenas porque **toda** escrita nesse caminho é negada; a regra também não restringe ao proprietário.

**DEF-03 — Ponto salvo durante uma sincronização é perdido** · Média (latente)  
*Caso:* CT-OFF-11. *Passos:* fila com 1 ponto; servidor simulado lento; durante o envio, `savePoint(novo)`; o servidor confirma. *Esperado:* "novo" pendente. *Obtido:* fila vazia — "novo" foi perdido.  
*Causa:* `offline_sync_service.dart`, `_syncPending` persiste a lista carregada no início do ciclo (`queue.removeWhere…; _persistQueue(prefs, queue)`), sobrescrevendo inclusões concorrentes.  
*Severidade:* hoje nenhum fluxo chama `savePoint` (ver DEF-04), portanto o defeito é latente; torna-se **crítico** se a fila for ligada ao rastreamento. *Correção sugerida:* recarregar a fila antes de persistir e remover apenas os IDs confirmados.

**DEF-04 — Indicador de pendentes não reflete a fila real** · Alta · *confirmado em dispositivo (CT-UI-02)*  
*Caso:* CT-OFF-09b. *Passos:* 3 pontos pendentes no SQLite usado pelo rastreamento; consultar a fonte do indicador da MapScreen (`offlinePendingCountProvider` → `OfflineSyncService`). *Esperado:* 3. *Obtido:* 0.  
*Causa:* o rastreamento grava no SQLite, mas o indicador conta a fila SharedPreferences, que não é alimentada por nenhum fluxo. O usuário vê "0 pendentes" com dados ainda não enviados.

**DEF-05 — Alertas de atracação e saída suprimidos** · Média · *atracação confirmada em dispositivo (CT-GEO-03)*  
*Casos:* CT-GEO-03, CT-GEO-09. *Passos (03):* acompanhamento ativo; posições 2000 → 1000 → 600 → 240 → 100 m em poucos segundos. *Esperado:* "Aproximando-se" e "Atracado". *Obtido:* apenas "Aproximando-se do Porto". *Passos (09):* embarcação atracada; 100 → 600 → 1500 m. *Esperado:* "Saiu do Porto". *Obtido:* "Aproximando-se do Porto" e nenhuma notificação de saída.  
*Causa:* `geofence_service.dart` usa `_lastNotificationTime[portoId]` comum a todos os tipos de evento (3 min) e trata a passagem A → P na saída como aproximação.

**DEF-06 — Estado de geofence oscila no limite** · Média  
*Caso:* CT-GEO-04b. *Passos:* 10 leituras alternando 1195/1205 m. *Esperado:* no máximo 1 transição. *Obtido:* 10 transições. As notificações ficaram limitadas a 1 pelo debounce (CT-GEO-04a aprovado), mas o estado exibido e os eventos emitidos alternam. *Causa:* ausência de histerese em `_calcularStatus`.

**DEF-07 — Leituras inválidas aceitas** · Média  
*Caso:* CT-RAS-11. *Passos:* inserir pontos com latitude 95 e −90,5, longitude 181 e precisão −1. *Esperado:* rejeição ou marcação. *Obtido:* os 4 pontos ficaram pendentes para sincronização sem marcação. Os limites válidos (±90/±180) foram aceitos corretamente. *Causa:* `insertLocation` e `_insertLocation` não validam os campos.

**DEF-08 — `copyWith` descarta `boatId`** · Baixa (latente)  
*Caso:* CT-RAS-12. *Obtido:* `copyWith(speed: 4.2).boatId == ''`; pontos de embarcações diferentes são considerados iguais (`props` sem `boatId`). Nenhum fluxo de produção usa `LocationModel.copyWith` hoje.

**DEF-09 — CPF duplicado aceito** · Alta  
*Caso:* CT-AUT-03. *Passos:* cadastrar `primeiro@teste.example` e depois `segundo@teste.example` com o CPF 529.982.247-25. *Esperado:* segundo cadastro recusado. *Obtido:* dois perfis com o mesmo CPF. *Causa:* `auth_repository.dart`, `signUp` não consulta CPFs existentes. O bloqueio de e-mail repetido funciona (provedor).

**DEF-10 — Conta inativa autentica** · Alta  
*Caso:* CT-SEG-05. *Passos:* perfil com `isActive=false`; login com credenciais corretas. *Esperado:* acesso negado. *Obtido:* perfil retornado e sessão iniciada. *Causa:* `signIn`/`getCurrentUser` não verificam `isActive`.

**DEF-11 — CPF em log** · Alta · *confirmado em dispositivo (CT-SEG-03)*  
*Caso:* CT-SEG-03. *Evidência:* `lib/data/repositories/auth_repository.dart:38: debugPrint('[signUp] Salvando no Firestore: ${user.toMap()}')`. `debugPrint` também imprime em builds release; o mapa contém CPF e e-mail.

**DEF-12 — Release com chave de depuração** · Alta · *confirmado no APK publicado (CT-SEG-11)*  
*Caso:* CT-SEG-11. *Evidência:* `android/app/build.gradle.kts:38: signingConfig = signingConfigs.getByName("debug")` dentro de `buildTypes.release`. Já registrado como R-12/P-07; permanece aberto.

**DEF-13 — Mensagem técnica no login** · Média · *confirmado em dispositivo (CT-AUT-05)*  
*Caso:* CT-AUT-05. *Passos:* login com senha errada (repositório retorna `FirebaseAuthFailure('Credenciais inválidas', code: 'invalid-credential')`). *Esperado:* "Credenciais inválidas". *Obtido:* SnackBar "Failure(message: Credenciais inválidas, code: invalid-credential)". *Causa:* `login_screen.dart` e `signup_screen.dart` exibem `e.toString()`. Com o Firebase real, a mensagem exibida é a do SDK, em inglês.

**DEF-14 — Contraste insuficiente** · Média  
*Caso:* CT-UI-03 (login e cadastro). *Obtido:* razões 4,22:1 e 4,23:1 para texto de 14 px (mínimo 4,5:1). Valor compatível com a cor primária `#1976D2` sobre o fundo `#F5F5F5` do tema.

**DEF-15 — Controle tocável sem rótulo** · Média  
*Caso:* CT-UI-03 (login e cadastro). *Obtido:* falha da diretriz "Tappable widgets should have a semantic label". Causa provável: `IconButton` de visibilidade da senha sem `tooltip` (`login_screen.dart:107`; equivalentes em `signup_screen.dart`).

**DEF-16 — Overflow no cadastro** · Média  
*Caso:* CT-UI-05. *Passos:* tela 320 × 568 dp, escala de fonte 1,5, abrir o cadastro. *Obtido:* "A RenderFlex overflowed by 182 pixels on the right". A tela de login passou nas mesmas condições.

**DEF-17 — Capacidade inválida aceita** · Média  
*Caso:* CT-EMB-07. *Passos:* nome e tipo válidos; capacidade "abc" (e, em outro teste, "-5"); Salvar. *Esperado:* erro no campo. *Obtido:* validação aprovada e fluxo de salvamento iniciado; "abc" seria gravado como 0 (`int.tryParse(...) ?? 0`). Campos vazios são bloqueados corretamente.

**DEF-18 — Separador decimal** · Baixa  
*Caso:* CT-UI-04. *Obtido:* "1.5 km" e "12.6 km/h"; esperado "1,5 km" e "12,6 km/h" (RI-08). Também observado no painel do passageiro no aparelho ("25.4 km/h", "2.4 km").

**DEF-19 — CPF completo no perfil** · Baixa  
*Caso:* CT-AUT-12 (dispositivo). *Obtido:* o perfil do passageiro QA exibe "111.444.777-35". *Observação:* RF-PER-01 exige apenas que credenciais não sejam expostas; o mascaramento foi premissa do EAPT. Confirmar com o responsável pelo produto e, se aceito, ajustar o resultado esperado do caso.

**DEF-20 — Posição antiga ocultada sem aviso** · Baixa  
*Caso:* CT-PAS-03 (dispositivo). *Passos:* gravar a posição ao vivo da embarcação com 5 min de atraso. *Obtido:* a embarcação sai da lista "Em viagem" e do mapa, sem indicação ao passageiro. RN-15 é atendida (não aparece como tempo real), mas RF-PAS-03 pede que dados antigos sejam identificados (AT-07). *Causa:* `trackedUsersProvider` descarta posições com mais de 120 s.

**DEF-21 — Lista não atualiza após desativar embarcação** · Média  
*Caso:* CT-EMB-09 (dispositivo, duas execuções). *Passos:* "Minhas Embarcações" → menu da "QA Lancha Ativa 2" → Deletar → confirmar. *Esperado:* a embarcação sai da lista e o documento permanece com `isActive=false`. *Obtido:* documento correto, mas a embarcação continuou visível por mais de 10 s. *Causa provável:* a tela não reflete a invalidação de `userBoatsProvider` após `deleteBoatProvider`.

**DEF-22 — Agenda sem chegada estimada** · Média  
*Caso:* CT-AGE-01 (dispositivo). *Obtido:* o formulário "Nova Viagem Agendada" tem embarcação, partida, destino, paradas, data/hora de saída, vagas e observações, mas não tem chegada estimada; `estimatedArrivalMs` nunca é preenchido (`trip_calendar_screen.dart`, `_save`).

**DEF-23 — Vagas negativas aceitas** · Média  
*Caso:* CT-AGE-07 (dispositivo). *Passos:* vagas "−5", saída na data atual. *Obtido:* "Viagem agendada com sucesso!". *Causa:* `availableSeats: int.tryParse(...)` sem validação de faixa.

**DEF-24 — Diálogo de início de viagem usa contexto descartado** · Média  
*Caso:* CT-RAS-01 (dispositivo). *Passos:* Iniciar → embarcação → rota personalizada → Iniciar rastreamento. *Obtido:* o rastreamento inicia, mas o callback de conclusão lança "This widget has been unmounted, so the State no longer has a context" e a confirmação "Rastreamento iniciado: …" nunca é exibida; em caso de erro, a mensagem de falha também não seria exibida. *Causa:* `boat_selection_dialog.dart:433` — `Navigator.pop(context)` antes de `startTrackingProvider`, e o `.then` usa `context.mounted` do diálogo já desmontado.

### 6.3 Observações sem caso reprovado

| ID | Observação | Origem |
|---|---|---|
| OBS-01 | Quando o perfil não é persistido após 3 tentativas, a credencial criada no Firebase Auth não é removida (conta órfã). Depende da decisão AT-03. | RB-08 |
| OBS-02 | A fila SQLite só é sincronizada pelo isolate de background durante uma viagem ativa; `syncOfflineLocationsProvider` não é usado. Confirmar no PROC-06. | RB-03 |
| OBS-03 | O roteador não tem guarda de autenticação; confirmar no CT-SEG-09. | RB-14 |
| OBS-04 | O `onSync` de `main.dart` regrava o ponto com `accuracy: 0`, `userType: ''` e `userName: ''` usando `merge: true`, o que sobrescreve esses campos se o documento já existir. | Inspeção de `main.dart` |
| OBS-05 | 6 avisos do analisador em `lib/`, reconfirmados em C2 (2 `invalid_use_of_protected_member` em `trip_calendar_screen.dart`, 1 `unawaited_return_in_try_block` em `local_database.dart:141`, imports e variável não usados). Não bloqueiam RNF-MAN-01. | PROC-03 |
| OBS-06 | Posições com mais de 120 s são ocultadas do mapa em vez de sinalizadas (AT-07); registrado como DEF-20 após o teste em dispositivo. | RB-17 |
| OBS-07 | Após o cadastro, o app volta à tela de login, mas a nova conta continua autenticada no Firebase; dependendo do tempo, o app redireciona sozinho para a área logada. | Dispositivo (sessão do passageiro) |
| OBS-08 | `main()` aguarda `Permission.notification.request()` antes do `runApp`: até o usuário responder ao diálogo do sistema, o app não exibe nenhuma tela própria. | Dispositivo |
| OBS-09 | Após a restauração da sessão, o primeiro toque em "Parar" não encerrou a viagem; o segundo, 1 min depois, encerrou. Não reproduzido de forma controlada; acompanhar no reteste. | Dispositivo |
| OBS-10 | O teste de integração existente e as sessões novas dependem do app em primeiro plano e do cabo USB; recomenda-se dispositivo dedicado (sem uso pessoal) para as próximas campanhas. | Dispositivo |
| TDEF-01 | Defeito do **script** `app_integration_test.dart`: espera a tela de login, mas numa instalação nova o app abre o onboarding; 2 dos 5 testes falham por isso. | Dispositivo |

---

## 7. Métricas

| Métrica (PT-ATD-001, seção 15) | Fórmula | Valor |
|---|---|---|
| Progresso de execução | executados ÷ planejados | 102 ÷ 126 = **81,0 %** |
| Taxa de aprovação | aprovados (integral + parcial) ÷ executados | 73 ÷ 102 = **71,6 %** |
| Taxa de aprovação dos testes automatizados no computador (C2) | aprovados ÷ executados | 219 ÷ 250 = **87,6 %** |
| Pass rate crítico | críticos aprovados ÷ críticos executados | 29 ÷ 40 = **72,5 %** |
| Cobertura de requisitos (planejada) | requisitos com caso ÷ total | 112 ÷ 112 = **100 %** |
| Cobertura de requisitos (executada) | requisitos com caso executado ÷ total | 100 ÷ 112 = **89,3 %** |
| Casos bloqueados | bloqueados ÷ planejados | 24 ÷ 126 = **19,0 %** (limite de alerta: 20 %) |
| Perda offline — SQLite (CT-OFF-02/04/07) | não recuperados ÷ aceitos | **0 %** |
| Perda offline — dispositivo, 60 min (CT-OFF-12) | pontos locais ausentes no Firestore ÷ pontos locais | 0 ÷ 715 = **0 %** |
| Duplicidade — dispositivo (CT-OFF-12) | timestamps repetidos ÷ documentos | 0 ÷ 909 = **0 %** |
| Perda offline — fila `OfflineSyncService` (CT-OFF-11) | não recuperados ÷ aceitos | 1 ÷ 2 = **50 %** no cenário concorrente (componente não ligado ao rastreamento) |
| Duplicidade (CT-OFF-05, CT-NF-08) | duplicados ÷ sincronizados | **0 %** |
| Densidade de defeitos por área | defeitos por área funcional | Interface/acessibilidade 6; segurança/autorização 5; calendário 2; embarcações 2; offline 2; geofencing 2; rastreamento/dados 3; autenticação 1; passageiro 1 |
| Taxa de reabertura | reabertos ÷ retestados | não aplicável (nenhuma correção entre C1 e C2) |

**Medições em dispositivo (C1):** atualização ao passageiro p50 124 ms / p95 284 ms (n = 44); primeiro envio após reconexão 1,9 s e fila de ~715 pontos esvaziada em ~12 min; início do rastreamento 3,5 s; cadastro 2,0–2,7 s; login 4,1 s; 13 pontos gravados no primeiro minuto de viagem (um a cada ≈ 5 s).

**Medições de desempenho (host, C2, indicativas):** processamento local de um ponto (Kalman + SQLite) p95 = 3,1 ms (n = 60; limite 2 s); inserção de 5.000 pontos em ≈ 12,3 s e consulta do lote com 5.000 pendentes < 1 ms; início da sincronização após reconexão simulada < 1 s (limite 30 s).

---

## 8. Avaliação frente aos critérios de saída

| Critério (PT-ATD-001, seção 5.6) | Situação | Atendido |
|---|---|---|
| 100 % dos casos executados ou formalmente justificados | 24 bloqueados, justificados (seção 5.1); execução pendente | Não |
| 100 % dos requisitos cobertos | 100 % planejado; 89,3 % exercitado | Parcial |
| ≥ 95 % de aprovação geral | 71,6 % | Não |
| 100 % dos casos críticos aprovados | 72,5 % dos executados; 5 críticos bloqueados | Não |
| Nenhum defeito crítico ou alto aberto | 1 crítico e 5 altos abertos | Não |
| Regressão automatizada 100 % aprovada | Em C2, 23 testes Flutter e 8 de regras reprovam (todos refletem defeitos) | Não |
| Teste offline aprovado sem perda ou duplicação | 60 min em dispositivo: 715 pontos, 0 % de perda, 0 % de duplicidade (CT-OFF-12) | **Sim** |
| Regras Firebase restritivas aprovadas | Regras vigentes reprovadas; proposta aprovada (não implantada) | Não |
| Riscos residuais aceitos | Pendente de decisão | Não |
| Relatório de resumo e termo de aceite | Este relatório emitido; termo não aplicável | Parcial |

**Decisão recomendada (seção 17.3 do PT-ATD-001): rejeitar** a versão 1.0.0+1 nesta iteração, por haver defeito crítico (DEF-01), defeitos altos e falha em requisitos Must (RNF-SEG-02, RNF-SEG-03, RNF-SEG-07, RNF-USA-05).

---

## 9. Riscos residuais e recomendações

### 9.1 Correções priorizadas

| Ordem | Ação | Defeitos | Esforço estimado |
|---|---|---|---|
| 1 | Implantar regras Firestore/Storage de menor privilégio (Apêndice B) e manter a suíte `suite/firebase_rules` na regressão | DEF-01, DEF-02 | Baixo — regras e testes prontos |
| 2 | Remover `debugPrint` com dados pessoais; configurar keystore de produção | DEF-11, DEF-12 | Baixo |
| 3 | Verificar unicidade de CPF (documento índice `cpfs/{cpf}` em transação) e bloquear contas inativas no login | DEF-09, DEF-10 | Médio |
| 4 | Ligar o indicador de pendentes ao `LocalDatabaseService.getPendingCount()` e sincronizar a fila SQLite também fora da viagem | DEF-04, OBS-02 | Médio |
| 5 | Debounce por tipo de evento e histerese no geofencing | DEF-05, DEF-06 | Baixo |
| 6 | Validar coordenadas/precisão antes de gravar; corrigir `_syncPending` e `copyWith` | DEF-07, DEF-03, DEF-08 | Baixo |
| 7 | Mensagens de erro amigáveis, contraste, `tooltip` nos ícones, layout responsivo, validação de capacidade e formato numérico pt-BR | DEF-13 a DEF-18 | Baixo |
| 8 | Atualizar a lista após desativar embarcação; campo de chegada estimada e validação de vagas na agenda; não usar o `context` do diálogo após fechá-lo; sinalizar posição antiga | DEF-20 a DEF-24 | Baixo |

### 9.2 Riscos residuais

| Risco | Situação após esta execução |
|---|---|
| R-02 Regras permissivas | **Materializado** (DEF-01); mitigação pronta, não implantada |
| R-03 Background em fabricantes diferentes | Parcialmente mitigado no Moto G54 — captura contínua por mais de 2 h com o app em segundo plano, restauração após encerramento do processo e sincronização após 60 min offline; tela bloqueada e outros fabricantes não avaliados |
| R-04 Divergência SQLite × SharedPreferences | **Materializado** no indicador (DEF-04, DEF-03); a fila SQLite do rastreamento não perdeu dados em 60 min offline |
| R-05 GPS instável afeta geofence/ETA | **Materializado** parcialmente (DEF-06); ETA correto nos limites |
| R-08 Vazamento de CPF | **Materializado** (DEF-09 integridade, DEF-11 log, DEF-01 acesso) |
| R-12 Assinatura de depuração | **Materializado** (DEF-12) |

### 9.3 Próximos passos

1. Corrigir DEF-01, DEF-11 e DEF-12 e reexecutar a suíte desta pasta (meta: 0 falhas em PROC-01/02/03) e as sessões em dispositivo.
2. Recriar os scripts da campanha em dispositivo (sessões do passageiro e do barqueiro, simulador) dentro de `suite/`, já que os da v1.1 não estão mais no repositório, e corrigir os pontos de entrada `integration_test/*.dart`.
3. Criar um projeto Firebase exclusivo de teste (PP-03), para que as sessões em dispositivo não dependam do projeto do app.
4. Executar os roteiros ainda bloqueados: negar/revogar permissão, segunda viagem e tela bloqueada (PROC-05), sessão de 2 h e inicialização a frio (PROC-10) e matriz de APIs 24/30/33/34 (PROC-04).
5. Executar PROC-12 com dois passageiros e dois barqueiros e aplicar o SUS.
6. Emitir nova versão deste relatório com os casos bloqueados executados e os defeitos retestados.

---

## 10. Correções e reteste (campanha C3, 03/11/2026)

As correções seguiram a ordem da seção 9.1 e foram feitas na branch `fix/aceite-v1.1`, a partir do commit `be91ddb`. Cada correção foi confirmada pelo caso de teste que antes reprovava. Nenhum teste teve a asserção afrouxada; as três alterações de teste necessárias estão na seção 10.2.

### 10.1 Status dos defeitos

**Estados:** **Corrigido** — correção no código e caso aprovado no computador; **Corrigido, aguardando publicação** — correção pronta e testada, mas só tem efeito em produção após uma ação da seção 10.4; **Corrigido, aguardando reteste em dispositivo** — defeito observado só no aparelho, correção feita sem reexecução no aparelho; **Aberto** — depende de decisão do responsável pelo produto.

| ID | Sev. | Correção | Arquivos principais | Verificação (C3) | Estado |
|---|---|---|---|---|---|
| DEF-01 | Crítica | Regras de menor privilégio em `docs/FIRESTORE_RULES.txt`, com três lacunas da proposta da v2.0 fechadas: listagem da caixa de entrada (`allow list` por `participants`), campos de controle do perfil imutáveis (`isActive`, `userType`, `uid`, `createdAt`) e índice de CPF. Publicação versionada por `firebase.json` na raiz | `docs/FIRESTORE_RULES.txt`, `firebase.json` | 27 de 27 testes de regras; CT-SEG-01 (E) aprovado | Corrigido, aguardando publicação |
| DEF-02 | Média | Regra de Storage cobre `boat_images/{boatId}.jpg` e restringe escrita ao dono | `docs/STORAGE_RULES.txt` | CT-EMB-06 (R e E), CT-SEG-06/07 | Corrigido, aguardando publicação |
| DEF-03 | Média | `_syncPending` relê a fila e remove apenas os ids confirmados | `offline_sync_service.dart` | CT-OFF-11 | Corrigido |
| DEF-04 | Alta | `getPendingCount()` soma a fila SQLite do rastreamento; o provider do mapa também reconsulta a cada 5 s, porque o isolate de background não emite eventos | `offline_sync_service.dart`, `geofence_provider.dart` | CT-OFF-09 (a) e (b) | Corrigido |
| DEF-05 | Média | Intervalo mínimo entre alertas por porto **e** por tipo de evento; atracado → aproximando não anuncia aproximação | `geofence_service.dart` | CT-GEO-03, CT-GEO-09 | Corrigido |
| DEF-06 | Média | Histerese de 20 m para sair de uma zona; entrada continua no raio exato (CT-GEO-01 preservado) | `geofence_service.dart` | CT-GEO-04 (a) e (b) | Corrigido |
| DEF-07 | Média | `LocationModel.isValidReading`; leituras inválidas descartadas no `LocalDatabaseService` e no isolate de background, antes do filtro de Kalman e da posição ao vivo | `location_model.dart`, `local_database.dart`, `background_tracking_service.dart` | CT-RAS-11 | Corrigido |
| DEF-08 | Baixa | `copyWith` e `props` incluem `boatId` | `location_model.dart` | CT-RAS-12 | Corrigido |
| DEF-09 | Alta | Índice `cpfs/{cpf}` gravado na mesma transação do perfil; a regra só aceita perfil com CPF reservado para o próprio uid e nunca sobrescreve o índice; em conflito, a credencial recém-criada no Auth é removida (também resolve OBS-01 neste cenário). Script `tool/cpf_index/` preenche o índice dos perfis existentes | `firestore_datasource.dart`, `auth_repository.dart`, `firebase_auth_datasource.dart`, regras, `tool/cpf_index/` | CT-AUT-03 (b) e (d); 3 testes de regras CT-AUT-03; script verificado no emulador | Corrigido, aguardando publicação |
| DEF-10 | Alta | Conta com `isActive == false` tem a sessão encerrada e recebe "Esta conta está desativada" no login por e-mail, no login com Google e na restauração de sessão; a tela de abertura volta ao login; a regra impede o usuário de se reativar | `auth_repository.dart`, `splash_screen.dart`, regras | CT-SEG-05 (a) e (b); CT-SEG-05 e CT-SEG-08 nas regras | Corrigido |
| DEF-11 | Alta | Removido o log do perfil; logs restantes sem dados pessoais; `debugPrint` desligado em release nos dois isolates | `auth_repository.dart`, `core/utils/release_logging.dart`, `main.dart`, `background_tracking_service.dart` | CT-SEG-03 | Corrigido |
| DEF-12 | Alta | `buildTypes.release` usa `signingConfigs.release`, lido de `android/key.properties` (ignorado pelo git; modelo em `key.properties.example`). Sem o arquivo, o build release falha em vez de usar a chave de depuração | `android/app/build.gradle.kts` | CT-SEG-11 | Corrigido, aguardando publicação (gerar a chave) |
| DEF-13 | Média | `mensagemAmigavel()` traduz códigos do Firebase e falhas internas para português; aplicada em login, cadastro, lista de embarcações e início de viagem | `core/errors/error_messages.dart` | CT-AUT-05 | Corrigido |
| DEF-14 | Média | `TextButton` com `primaryDark` (≈ 5,3:1) e textos cinza `grey[700]` | `theme.dart`, `login_screen.dart`, `signup_screen.dart` | CT-UI-03 contraste (login e cadastro) | Corrigido |
| DEF-15 | Média | `tooltip` nos botões de mostrar/ocultar senha e de voltar | `login_screen.dart`, `signup_screen.dart` | CT-UI-03 rótulo semântico | Corrigido |
| DEF-16 | Média | Lista de tipo de usuário com `isExpanded: true` | `signup_screen.dart` | CT-UI-05 /signup | Corrigido |
| DEF-17 | Média | Capacidade exige inteiro maior que zero, com mensagem no campo | `boat_registration_screen.dart` | CT-EMB-07 (b) e (c) | Corrigido |
| DEF-18 | Baixa | `formatDecimal()` com vírgula decimal em todas as distâncias e velocidades exibidas (telas, painel do passageiro, mapa, notificação de rastreamento) | `core/utils/formatters.dart` e 9 arquivos de tela/serviço | CT-UI-04, CT-PAS-04 | Corrigido |
| DEF-19 | Baixa | — | — | — | Aberto (decisão: mascarar o CPF ou ajustar o resultado esperado de CT-AUT-12) |
| DEF-20 | Baixa | — | — | — | Aberto (decisão AT-07: sinalizar posição antiga em vez de ocultá-la) |
| DEF-21 | Média | A remoção da foto passou a ser de melhor esforço (ignora `object-not-found`) e não interrompe a desativação; a lista é recarregada mesmo após falha. Causa identificada na inspeção do código: a exceção do Storage interrompia o fluxo antes da invalidação da lista | `boat_repository.dart`, `firebase_storage_datasource.dart`, `boat_list_screen.dart` | Inspeção e análise estática | Corrigido, aguardando reteste em dispositivo |
| DEF-22 | Média | Campo "Chegada estimada" na agenda, gravado em `estimatedArrivalMs`; chegada anterior à partida é recusada | `trip_calendar_screen.dart` | Inspeção e análise estática | Corrigido, aguardando reteste em dispositivo |
| DEF-23 | Média | Vagas exigem inteiro ≥ 0, com mensagem no campo | `trip_calendar_screen.dart` | Inspeção e análise estática | Corrigido, aguardando reteste em dispositivo |
| DEF-24 | Média | `ScaffoldMessenger` e cor de erro capturados antes de fechar o diálogo; confirmação e erro exibidos na tela de baixo | `boat_selection_dialog.dart` | Inspeção e análise estática | Corrigido, aguardando reteste em dispositivo |

Resumo: 22 de 24 defeitos corrigidos no código. Dos 6 críticos e altos, 3 estão encerrados (DEF-04, DEF-10, DEF-11) e 3 aguardam publicação (DEF-01, DEF-09, DEF-12). DEF-19 e DEF-20, ambos de severidade baixa, aguardam decisão do produto.

### 10.2 Alterações na suíte

| Alteração | Motivo |
|---|---|
| `rules.test.mjs`: 9 testes novos (18 → 27) | Cobrir a consulta real da caixa de entrada (CT-HCH-01), a imutabilidade dos campos de controle do perfil (CT-SEG-08), a autorreativação de conta inativa (CT-SEG-05) e o índice de CPF (CT-AUT-03). A proposta da v2.0 reprova 6 deles (`resultados/regras_proposta_saida.txt`); se publicada como estava, **teria quebrado a caixa de entrada do barqueiro** |
| `auth_repository_test.dart`: 2 testes novos (9 → 11) | CT-AUT-03 (d): CPF recusado não deixa credencial órfã; CT-SEG-05 (b): sessão restaurada de conta inativa é encerrada |
| `helpers/fakes.dart`: `createUserWithUniqueCpf` e `deleteCurrentUser` | Os dublês implementam a nova interface dos *datasources*, com a mesma semântica do índice |
| `modelos_ct_test.dart` (CT-PAS-04): oráculo `'18.0'` → `'18,0'` | O EAPT pede "km/h com 1 casa"; o literal com ponto fixava o próprio DEF-18 no teste, em conflito com RI-08/CT-UI-04 |
| `offline_sync_service_test.dart` (CT-OFF-09b): `clearAll()` ao final | O teste deixava 3 pontos no SQLite; com a correção do DEF-04 eles passariam a contar nos testes seguintes. Nenhuma asserção mudou |

### 10.3 Execução

**Ambiente:** o mesmo da campanha C2 (seção 2.1), na branch `fix/aceite-v1.1`.

| Etapa | Procedimento | Comando | Resultado | Evidência (`resultados/`) |
|---|---|---|---|---|
| 1 | PROC-03 | `flutter analyze lib` | 0 erros, 6 avisos (os mesmos de OBS-05), 61 informativos | `flutter_analyze_lib.txt` |
| 2 | PROC-01/03 | `flutter test suite/gqs suite/unit suite/widget suite/static` | **234 testes: 234 aprovados**, 0 reprovados, 0 ignorados | `flutter_test_resultado.json`, `flutter_test_saida.txt`, `resumo_flutter.txt` |
| 3 | PROC-02 | `npm test` (regras vigentes de `docs/`) | **27 testes: 27 aprovados** | `regras_vigente_saida.txt`, `regras_vigente_junit.xml` |
| 4 | PROC-02 | `RULES=proposta npm test` (proposta da v2.0, registro) | 27 testes: 21 aprovados, 6 reprovados (lacunas da seção 10.2) | `regras_proposta_saida.txt`, `regras_proposta_junit.xml` |
| 5 | — | `node consolidar_por_caso.mjs` | 79 casos com teste no computador; **0 reprovados** | `resumo_por_caso.json` |
| 6 | — | `tool/cpf_index/verificar_no_emulador.mjs` (Firestore Emulator) | Simulação não grava; CPF único indexado; CPF duplicado listado e não indexado; saída mascara o CPF; execução repetida não duplica | saída do console |
| — | PROC-04 a PROC-13 | — | Não executados (sem aparelho conectado) | — |

### 10.4 Critérios de saída reavaliados e ações para o aceite

| Critério (PT-ATD-001, seção 5.6) | C2 | C3 | Atendido |
|---|---|---|---|
| Regressão automatizada 100 % aprovada | 31 reprovados | 261 de 261 | **Sim** |
| Regras Firebase restritivas aprovadas | vigentes reprovadas | vigentes 27 de 27 | **Sim** no código; falta publicar |
| Nenhum defeito crítico ou alto aberto | 1 crítico, 5 altos | 0 no código; 3 aguardando publicação | **Parcial** |
| 100 % dos casos críticos aprovados | 72,5 % | críticos com teste no computador aprovados; críticos de dispositivo e bloqueados pendentes | **Parcial** |
| ≥ 95 % de aprovação geral | 71,6 % | 79 de 79 casos no computador; casos de dispositivo ainda com o resultado de C1 | **Parcial** |
| 100 % dos casos executados ou justificados | 24 bloqueados | 24 bloqueados | Não |
| Teste offline sem perda ou duplicação | Sim (C1) | Sim (C1); a correção do DEF-04 não altera a fila SQLite | Sim |

Ações necessárias para o aceite, em ordem:

1. **Publicar as regras** (`firebase deploy --only firestore:rules,storage --project fir-capdex`, na raiz). Na primeira publicação, autorizar a integração Storage → Firestore usada por `firestore.get` na regra de Storage. Antes, fazer um teste rápido em aparelho: login, caixa de entrada, envio de foto e rastreamento.
2. **Preencher o índice de CPFs** dos perfis existentes (`tool/cpf_index`, primeiro em simulação). Decidir manualmente os CPFs já duplicados que o script listar.
3. **Gerar a chave de produção** (`android/key.properties.example`) e guardá-la com backup. Quem instalou o APK atual, assinado com a chave de depuração, precisará desinstalar o app antes de instalar o novo; avisar na página de download.
4. **Retestar em dispositivo** os casos de DEF-04, DEF-05, DEF-11, DEF-12, DEF-13 e DEF-21 a DEF-24 (PROC-04 a PROC-09).
5. Decidir DEF-19 e DEF-20; executar ou justificar os 24 casos bloqueados; realizar PROC-12 (aceitação com usuários e SUS).

**Riscos residuais da correção:** (a) as contas criadas antes da publicação das regras com CPF repetido continuam repetidas até a decisão manual da ação 2; (b) o `applicationId` continua `com.example.amazontrackdata`, porque o `google-services.json` está vinculado a esse pacote — trocá-lo exige registrar um novo app Android no Firebase; (c) o bloqueio de conta inativa é aplicado no app e no próprio perfil, mas as regras das demais coleções não consultam `isActive`, o que exigiria uma leitura extra por gravação; (d) os 6 avisos de análise estática de OBS-05 permanecem.

**Parecer v3.0: aceite condicionado** à conclusão das ações 1 a 4. Concluídas, os critérios de defeitos críticos e altos e de regras restritivas ficam atendidos; a ação 5 completa os critérios de execução e de aceitação.

---

## Apêndice A — Saídas resumidas (campanha C2)

**Flutter (PROC-01/03):** `00:17 +209 -23: Some tests failed.` — lista completa em `resultados/flutter_test_saida.txt`.

| Arquivo | Testes | Aprovados | Reprovados |
|---|---:|---:|---:|
| `gqs/` (7 arquivos herdados) | 105 | 105 | 0 |
| `unit/validators_ct_test.dart` | 20 | 20 | 0 |
| `unit/modelos_ct_test.dart` | 22 | 20 | 2 |
| `unit/offline_sync_service_test.dart` | 16 | 14 | 2 |
| `unit/geofence_service_test.dart` | 19 | 15 | 4 |
| `unit/local_database_test.dart` | 9 | 8 | 1 |
| `unit/location_repository_test.dart` | 8 | 8 | 0 |
| `unit/auth_repository_test.dart` | 9 | 7 | 2 |
| `static/inspecao_configuracao_test.dart` | 8 | 4 | 4 |
| `widget/telas_test.dart` | 16 | 8 | 8 |
| **Subtotal Flutter** | **232** | **209** | **23** |
| `firebase_rules/rules.test.mjs` (regras vigentes) | 18 | 10 | 8 |
| **Total** | **250** | **219** | **31** |

**Testes reprovados e defeito correspondente:**

| Teste | Defeito |
|---|---|
| CT-AUT-03 (b) CPF já cadastrado é recusado | DEF-09 |
| CT-SEG-05 conta inativa não inicia sessão | DEF-10 |
| CT-RAS-11 lat 95, lat −90,5, lon 181 e precisão −1 não entram na fila de sincronização | DEF-07 |
| CT-RAS-12 `copyWith` preserva `boatId` | DEF-08 |
| CT-RAS-12 pontos de embarcações diferentes não são iguais | DEF-08 |
| CT-GEO-03 cruzar 250 m em seguida notifica atracação | DEF-05 |
| CT-GEO-04 estado não alterna a cada leitura (histerese) | DEF-06 |
| CT-GEO-09 saída do porto notifica "Saiu do Porto" sem anunciar aproximação | DEF-05 |
| CT-UI-04 números em pt-BR: "1,5 km" e "12,6 km/h" | DEF-18 |
| CT-OFF-09 (b) indicador do mapa reflete pontos pendentes do rastreamento (SQLite) | DEF-04 |
| CT-OFF-11 ponto salvo durante uma sincronização não é perdido | DEF-03 |
| CT-SEG-03 nenhum log registra perfil, CPF, senha ou token | DEF-11 |
| CT-SEG-11 build release não é assinado com a chave de depuração | DEF-12 |
| CT-SEG-01 (E) regras Firestore não liberam todo o banco a qualquer autenticado | DEF-01 |
| CT-EMB-06 (E) regra de Storage cobre o caminho usado pelo app | DEF-02 |
| CT-AUT-05 login inválido: mensagem em português sem estrutura interna | DEF-13 |
| CT-EMB-07 (b) capacidade "abc" é rejeitada | DEF-17 |
| CT-EMB-07 (c) capacidade "-5" é rejeitada | DEF-17 |
| CT-UI-03 /login e /signup: tocáveis com rótulo semântico (2 testes) | DEF-15 |
| CT-UI-03 /login e /signup: contraste de texto ≥ 4,5:1 (2 testes; 4,23 e 4,22) | DEF-14 |
| CT-UI-05 /signup sem overflow (182 px) | DEF-16 |
| Regras: CT-SEG-01 terceiro C não lê o perfil (com CPF) de A | DEF-01 |
| Regras: CT-SEG-08 C não altera `userType`/`isActive` de A | DEF-01 |
| Regras: CT-EMB-02 C não edita a embarcação de A | DEF-01 |
| Regras: CT-HCH-04 C não lê / não grava na conversa A–B (2 testes) | DEF-01 |
| Regras: CT-HCH-10 C não grava no histórico de A | DEF-01 |
| Regras: CT-AGE-02 C não cancela a agenda de A | DEF-01 |
| Regras: CT-EMB-06 dono A envia foto no caminho usado pelo app | DEF-02 |

**Regras propostas (PROC-02):** `tests 18 · pass 18 · fail 0`.

**Análise estática (PROC-03):** `lib/` — `69 issues found`: 0 *error*, 6 *warning* (os mesmos da OBS-05), 63 *info*. Suíte — `34 issues found`: 0 *error*, 1 *warning* (`unnecessary_type_check` no teste herdado `gqs/models/route_model_test.dart`), 33 *info* de estilo nos testes herdados.

**Medições impressas pela suíte:**

```
CT-NF-01 p95 = 3.11 ms (n=60, host)
CT-NF-05 início do sync após reconexão = 0 ms (host)
CT-NF-06 inserção 5000 = 12339 ms; consulta lote = 0 ms
CT-AUT-05 mensagem exibida: "Failure(message: Credenciais inválidas, code: invalid-credential)"
CT-UI-05 /signup: A RenderFlex overflowed by 182 pixels on the right.
```

## Apêndice B — Proposta de regras e verificação

Arquivos: `suite/firebase_rules/firestore.rules.proposta` e `storage.rules.proposta`. Princípios:

- perfil (com CPF) legível e gravável apenas pelo próprio usuário;
- embarcações, rotas e agendas legíveis por autenticados e graváveis só pelo dono, sem troca de `ownerId` e sem exclusão de agendas;
- pontos, metadados e posição ao vivo graváveis só pelo próprio usuário e legíveis por autenticados (necessário para o acompanhamento);
- conversas restritas aos dois UIDs do `chatId`, com `senderId` igual ao autor;
- fotos em `boat_images/{boatId}.jpg` graváveis somente pelo dono da embarcação (consulta cruzada ao Firestore), imagem de até 5 MB.

Resultado com `RULES=proposta npm test`: **18 de 18 aprovados**, incluindo os testes positivos (dono edita a própria embarcação, participante lê a conversa, dono cancela a própria agenda e envia foto). Antes da implantação, as regras devem ser revisadas contra todas as consultas do app (por exemplo, a lista de conversas filtrada por `participants`).

## Apêndice C — Arquivos produzidos

Os entregáveis ficam em duas branches do repositório. A branch `documentacao` guarda os documentos, as evidências e uma cópia de registro da suíte como foi executada. A branch de código `fix/aceite-v1.1` guarda a suíte em uso, as correções e as regras vigentes.

**Branch `documentacao`** — caminhos relativos a `05_Teste_Verificacao_Validacao/` (`Trabalho3_…` abrevia `Trabalho3_Implementacao_Execucao_Relatorio`):

| Caminho | Conteúdo |
|---|---|
| `Trabalho2_Analise_e_Projeto_de_Testes/Analise_e_Projeto_de_Testes_AmazonTrackData.{md,docx,pdf}` | EAPT-ATD-001 v1.1 (Trabalho 2) |
| `Trabalho3_…/Relatorio_Resumo_Testes_AmazonTrackData.{md,docx,pdf}` | Este relatório (Trabalho 3) |
| `Trabalho3_…/suite/` | Cópia de registro da suíte executada nas campanhas C2 e C3 (`gqs/`, `unit/`, `widget/`, `static/`, `helpers/`, `firebase_rules/`, `README.md`). Para executar, use a cópia em `test/` da branch de código (tabela abaixo) |
| `Trabalho3_…/resultados/` | Saídas brutas (JSON, texto, JUnit), análise estática, resumo por arquivo e por caso, scripts de consolidação (`resumir.ps1`, `consolidar_por_caso.mjs`) |
| `Trabalho3_…/fontes/` e `Trabalho3_…/montar_relatorio.mjs` | Fontes deste relatório em Markdown e o script que as une em `Relatorio_Resumo_Testes_AmazonTrackData.md` |
| `ferramentas/md2doc.mjs` (com `package.json`) | Conversão dos entregáveis de Markdown para DOCX e PDF |

**Branch `fix/aceite-v1.1`** — caminhos relativos à raiz do repositório:

| Caminho | Conteúdo |
|---|---|
| `test/gqs/` | 105 testes herdados de GQS (modelos e validadores) |
| `test/unit/`, `test/widget/`, `test/static/` | Testes por caso CT-* (Flutter), executados pelo CI com `flutter test` |
| `test/helpers/` | Ambiente de host e dublês |
| `test/firebase_rules/` | Testes de regras, configuração do emulador e regras propostas |
| `test/README.md` | Instruções de execução |
| `pubspec.yaml` | Dependência de desenvolvimento `sqflite_common_ffi` |
| `docs/FIRESTORE_RULES.txt`, `docs/STORAGE_RULES.txt` | Regras de menor privilégio vigentes (DEF-01, DEF-02, DEF-09, DEF-10) |
| `firebase.json` | Aponta o `firebase deploy` para as regras de `docs/` |
| `android/key.properties.example` | Modelo da configuração da chave de produção (DEF-12) |
| `tool/cpf_index/` | Preenchimento do índice de CPFs dos perfis existentes e verificação no emulador (DEF-09) |
| `lib/` | Correções listadas na seção 10.1 |
