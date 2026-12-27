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

