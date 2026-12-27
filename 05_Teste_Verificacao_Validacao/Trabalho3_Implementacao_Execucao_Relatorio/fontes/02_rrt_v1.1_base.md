# RELATÓRIO DE IMPLEMENTAÇÃO, EXECUÇÃO E RESUMO DE TESTES

## AmazonTrackData

**Identificador:** RRT-ATD-001  
**Versão:** 1.1  
**Data:** 10 de outubro de 2026  
**Autor e responsável por QA:** João Gabriel da Silva Maciel  
**Instituição:** Universidade Federal do Amazonas — UFAM  
**Projeto:** PIBITI  
**Documentos de base:** Plano de Testes PT-ATD-001 (v1.8.3) e Especificação de Análise e Projeto de Testes EAPT-ATD-001 (v1.0)

---

## Controle do documento

### Histórico de revisões

| Data | Versão | Descrição | Autor |
|---|---:|---|---|
| 10/10/2026 | 1.0 | Emissão inicial: implementação da suíte, execução e resumo dos resultados | João Gabriel da Silva Maciel |
| 10/10/2026 | 1.1 | Campanha em dispositivo real (Moto G54 5G, Android 15) com o Firebase do projeto; inspeção do APK publicado; defeitos DEF-19 a DEF-24 | João Gabriel da Silva Maciel |

### Aprovações

| Papel | Nome | Data | Assinatura |
|---|---|---|---|
| Responsável pelo produto/projeto | João Gabriel da Silva Maciel |  |  |
| Gerente de testes/QA | João Gabriel da Silva Maciel |  |  |
| Responsável acadêmico | Carlos Alberto da Costa Barata |  |  |

---

## 1. Resumo executivo

Foi implementada uma suíte de testes automatizados a partir dos casos especificados no EAPT-ATD-001 e executada sobre a versão 1.0.0+1 do AmazonTrackData em duas frentes:

1. **No computador** — 267 testes: 249 em Flutter (unitários, de widget e de inspeção estática) e 18 de regras de segurança no Firebase Emulator.
2. **No dispositivo real** (Moto G54 5G, Android 15/API 35), com o Firebase do projeto (`fir-capdex`) e massa de teste dedicada — sessões automatizadas do passageiro e do barqueiro, simulador de barqueiro no PC, captura de notificações, queda de rede controlada, teste offline de 60 min e inspeção do APK publicado.

Ao todo, **102 dos 126 casos** foram executados. Os 24 restantes dependem de participantes de aceitação, de emuladores de outras versões do Android ou de roteiros que não foram autorizados nesta iteração (sessão de 2 h, rastreamento com tela bloqueada).

| Indicador | Resultado | Meta do PT-ATD-001 |
|---|---|---|
| Testes automatizados no computador | 267 (235 aprovados, 32 reprovados — 88,0 %) | — |
| Casos de teste executados | 102 de 126 (81,0 %) | 100 % |
| Casos aprovados (integral + parcial) | 73 de 102 executados (71,6 %) | ≥ 95 % |
| Casos críticos aprovados | 29 de 40 executados (72,5 %); 5 críticos bloqueados | 100 % |
| Requisitos exercitados por ao menos um caso executado | 100 de 112 (89,3 %) | 100 % |
| Defeitos registrados | 24 (1 crítico, 5 altos, 14 médios, 4 baixos) | 0 crítico/alto aberto |
| Latência de atualização para o passageiro (dispositivo) | p95 = 284 ms (n = 44) | p95 ≤ 10 s |
| Teste offline de 60 min (dispositivo) | 715 pontos gravados sem rede; 100 % sincronizados, 0 duplicados; 1º envio 1,9 s após religar | 0 % de perda e duplicidade; início ≤ 30 s |
| Análise estática (`flutter analyze`) | 0 erros, 7 avisos, 96 informativos | sem erro bloqueador |

**Parecer:** a versão 1.0.0+1 **não é recomendada para aceite**. O critério de saída "nenhum defeito crítico ou alto aberto" não é atendido: as regras do Firestore permitem que qualquer usuário autenticado leia o CPF de outro, edite embarcações alheias, leia conversas de terceiros e cancele viagens de outros barqueiros (DEF-01). A campanha em dispositivo confirmou no aparelho os defeitos de mensagem técnica no login (DEF-13), alerta de atracação suprimido (DEF-05), CPF em log (DEF-11), indicador de pendentes vazio com pontos ainda não enviados (DEF-04) e APK distribuído assinado com chave de depuração (DEF-12), e revelou seis defeitos novos (DEF-19 a DEF-24). No dispositivo, o teste offline de 60 min terminou **sem perda nem duplicidade** (715 pontos) e a restauração da viagem após o encerramento do processo funcionou. Uma proposta de regras de menor privilégio foi escrita e aprovada pelos mesmos 18 testes de regras (Apêndice B).

---

## 2. Identificação

### 2.1 Itens testados e configuração

| Item | Valor |
|---|---|
| Aplicativo | AmazonTrackData 1.0.0+1 |
| Código | branch `main`, commit `c9f1978`; `lib/` sem alterações locais |
| Regras avaliadas | `docs/FIRESTORE_RULES.txt` e `docs/STORAGE_RULES.txt` (vigentes) |
| Host de execução | Windows 11 Home 10.0.26300, x64 |
| Flutter / Dart | 3.47.6 (stable) / 3.13.5 |
| Node.js / firebase-tools | 24.16.0 / 13.35.1 (via `npx`) |
| Java | OpenJDK 17.0.19 |
| Emuladores | Cloud Firestore (porta 8080) e Cloud Storage (porta 9199), projeto `demo-atd` |
| Dispositivo Android (v1.1) | Motorola moto g54 5G (ZF524LK5TZ), Android 15 / API 35, fuso America/Boa_Vista (UTC−4) |
| Firebase (v1.1) | projeto `fir-capdex` (único do app), contas `@teste.example` e documentos com prefixo `qa-`, removidos ao final (`sim.mjs cleanup`) |
| APK inspecionado (v1.1) | `website/public/downloads/amazon-track.apk`, SHA-256 `38369e8a…c402`, versão 1.0.0 (1), `minSdk` 24, `targetSdk` 36 |
| Data da execução | 10/10/2026 |
| Executor | João Gabriel da Silva Maciel |

### 2.2 Referências

PT-ATD-001 v1.8.3; EAPT-ATD-001 v1.0; Documento de Requisitos v1.8.3; IEEE 829-2008 (*Test Log*, *Test Incident Report* e *Test Summary Report*); GRAHAM, D. et al. *Foundations of Software Testing*, 2007.

---

## 3. Implementação da suíte de testes

### 3.1 Estrutura

| Arquivo | Casos de teste | Testes | Técnica principal |
|---|---|---:|---|
| `testes/unit_test/validators/validators_test.dart` (existente) | — | 39 | Partição |
| `testes/unit_test/validators/validators_ct_test.dart` | CT-AUT-03, 08, 09, 10 | 30 | Partição e valor-limite |
| `testes/unit_test/models/*_model_test.dart`, `trip_summary_test.dart` (existentes) | — | 66 | Serialização |
| `testes/unit_test/models/modelos_ct_test.dart` | CT-RAS-03, 10, 12; CT-EMB-01, 08, 10; CT-HCH-02, 05..07; CT-AGE-01, 03, 05; CT-PAS-04 | 23 | Oráculo calculado |
| `testes/unit_test/services/offline_sync_service_test.dart` | CT-OFF-01..11; CT-NF-05, 08 | 16 | Injeção de falhas, tabela de decisão |
| `testes/unit_test/services/geofence_service_test.dart` | CT-GEO-01..09; CT-PAS-05; CT-UI-04 | 23 | Valor-limite, transição de estados |
| `testes/unit_test/data/local_database_test.dart` | CT-OFF-02, 05, 07; CT-RAS-03, 11; CT-NF-01, 06 | 12 | SQLite real (FFI), valor-limite |
| `testes/unit_test/data/location_repository_test.dart` | CT-RAS-08; CT-HCH-01, 08, 09; CT-OFF-01, 04; CT-NF-10 | 7 | Dublê de Firestore |
| `testes/unit_test/data/auth_repository_test.dart` | CT-AUT-01..07; CT-SEG-05 | 10 | Dublês de Auth e Firestore |
| `testes/unit_test/static/inspecao_configuracao_test.dart` | CT-SEG-03, 04, 11, 12; CT-COM-07, 08 | 6 | Inspeção automatizada |
| `testes/widget_test/auth_screens_test.dart` | CT-AUT-01..03, 05, 08; CT-EMB-07; CT-UI-01, 03, 05 | 17 | Widget, diretrizes WCAG |
| `testes/firebase_rules/rules.test.mjs` | CT-SEG-01, 02, 06..08; CT-EMB-02, 04, 06; CT-HCH-04, 10; CT-AGE-02, 04 | 18 | Tabela de decisão de autorização |
| **Total no computador** | **79 casos** | **267** | |
| `testes/integration_test/passageiro_dispositivo_test.dart` (v1.1) | CT-AUT-01, 02, 04, 05, 12; CT-AGE-06; CT-PAS-01..04, 06..08; CT-NF-02; CT-HCH-03; CT-GEO-02/03; CT-SEG-03 | 1 sessão, 14 verificações | Sistema em dispositivo, simulador de barqueiro |
| `testes/integration_test/barqueiro_dispositivo_test.dart` (v1.1) | CT-EMB-03, 05, 09; CT-AGE-01, 03, 07, 08; CT-RAS-01, 05; CT-OFF-12; CT-UI-02; CT-NF-05 (concluída pelo PC: CT-OFF-12, CT-NF-05, CT-RAS-05, CT-RAS-06, CT-RAS-07, CT-SEG-09) | 1 sessão, 10 verificações + conferência pelo PC | Sistema em dispositivo, 60 min offline |
| `testes/integration_test/app_integration_test.dart` (existente) | smoke e tela de login | 5 | Sistema em dispositivo |
| `testes/dispositivo/` (v1.1) | simulador `sim.mjs`, orquestradores e auxiliar de permissões | — | Apoio: massa, rede, notificações e limpeza |

Cada teste é nomeado com o identificador do caso (por exemplo, `CT-OFF-11 ponto capturado durante uma sincronização em andamento não é perdido`), o que permite consolidar o resultado por caso de forma automática (`testes/ferramentas/consolidar_resultados.py`).

### 3.2 Infraestrutura de teste

O aplicativo depende de serviços nativos que não existem fora do Android. Para executar a lógica real no host, foram criados os seguintes substitutos (`testes/unit_test/helpers/test_env.dart`):

| Dependência | Substituto | Efeito |
|---|---|---|
| `sqflite` | `sqflite_common_ffi` (dependência de desenvolvimento adicionada) | O `LocalDatabaseService` real grava em SQLite do host |
| `path_provider` | Canal simulado → diretório temporário exclusivo | Banco isolado por execução |
| `connectivity_plus` | Canal e fluxo de eventos simulados (`ConnectivityMock`) | Transições Wi-Fi/móvel/offline controladas pelo teste |
| `flutter_local_notifications` | Espião do canal (`NotificationSpy`) | Cada notificação exibida é registrada com título e texto |
| Firebase Auth / Firestore | Dublês em memória que implementam as interfaces dos *datasources* | Repositórios reais exercitados sem rede |
| Firebase (regras) | Firebase Emulator Suite + `@firebase/rules-unit-testing` | Regras vigentes avaliadas sem tocar a produção |

Nenhum arquivo de `lib/` foi alterado para viabilizar os testes.

### 3.3 Como executar

```
flutter pub get
flutter test testes/unit_test testes/widget_test
flutter analyze
cd testes/firebase_rules && npm install && npm test
RULES=proposta npm test        # verifica as regras propostas
python testes/ferramentas/consolidar_resultados.py
```

O passo a passo completo está em `testes/README.md`.

---

## 4. Execução

### 4.1 Registro de execução (resumo)

| Etapa | Procedimento | Comando | Duração | Resultado | Evidência |
|---|---|---|---|---|---|
| 1 | PROC-03 | `flutter analyze` | 23 s | 0 erros, 7 avisos, 96 informativos | `testes/resultados/flutter_analyze.txt` |
| 2 | PROC-01 | `flutter test testes/unit_test testes/widget_test` | 48 s | 249 testes: 225 aprovados, 24 reprovados | `flutter_test_resultado.json`, `flutter_test_saida.txt` |
| 3 | PROC-02 | `npm test` (regras vigentes) | ≈ 15 s | 18 testes: 10 aprovados, 8 reprovados | `regras_vigentes_saida.txt`, `regras_vigentes_junit.xml` |
| 4 | PROC-02 | `RULES=proposta npm test` | ≈ 15 s | 18 testes: 18 aprovados | `regras_proposta_saida.txt`, `regras_proposta_junit.xml` |
| 5 | — | `consolidar_resultados.py` | < 1 s | Consolidação por caso | `resumo_execucao.json` |
| 6 | PROC-04 | `flutter test integration_test/app_test.dart` (testes existentes) | 2 min | 5 testes: 3 aprovados, 2 reprovados por falha do script (ver 4.2) | `integracao_dispositivo_saida.txt` |
| 7 | PROC-07/08 | `sessao_passageiro.sh` (simulador + celular) | 12 min | 14 verificações: 11 aprovadas, 3 reprovadas; notificações e log capturados à parte; latência p95 284 ms | `dispositivo_passageiro_*`, `dispositivo_trip_*.jsonl`, `dispositivo_notificacoes.log`, `dispositivo_latencia.json` |
| 8 | PROC-04/05/06 | `sessao_barqueiro.sh` (60 min offline) e conferência pelo PC | ≈ 3 h | ver seção 4.3 | `dispositivo_barqueiro_*`, `dispositivo_rede_offline.log`, `dispositivo_foco_barqueiro.log`, `dispositivo_sync_observado.jsonl`, `dispositivo_comparacao_offline.json`, `dispositivo_remoto_trip.json` |
| 9 | PROC-09 | `apksigner`, `aapt` e busca de segredos no APK publicado | < 1 min | assinado com "CN=Android Debug"; sem segredos; `minSdk` 24 | `dispositivo_inspecao_apk.txt` |
| — | PROC-10 a PROC-13 | — | — | Não executados (sessão de 2 h e emuladores não autorizados; sem participantes de aceitação) | — |

### 4.2 Variações em relação ao planejado

1. **Dispositivo disponível a partir da v1.1.** Na emissão 1.0 não havia aparelho; na v1.1 o Moto G54 5G foi conectado e os procedimentos PROC-04 a PROC-09 foram executados. O responsável pelo produto autorizou o uso do projeto `fir-capdex` (com limpeza ao final) e o teste offline de 60 min, mas não a sessão de 2 h, os emuladores de API 30/33/34 nem o roteiro de tela bloqueada/minimizado; esses casos continuam bloqueados.
2. **firebase-tools.** A versão instalada (15.23.0) exige Java 21; o host tem Java 17. Os emuladores foram executados com `firebase-tools@13.35.1` via `npx`, sem alterar o ambiente global.
3. **Caminho de produção do rastreamento.** O isolate de background (`background_tracking_service.dart`) grava e sincroniza pontos por funções privadas que replicam a lógica do `LocalDatabaseService`. Essas funções não são acessíveis a testes de unidade; os casos CT-OFF foram executados sobre `LocalDatabaseService`, `LocationRepository` e `OfflineSyncService`, e a confirmação no caminho real depende do PROC-06.
4. **Tempo-limite.** O caso CT-NF-06 (5.000 pontos) excedeu o limite padrão de 30 s quando executado em paralelo com os demais arquivos; o limite do teste foi elevado para 3 min. O tempo de inserção medido (≈ 10,6 s para 5.000 pontos) não faz parte do critério do caso.
5. **Teste de integração existente.** Executado no aparelho na v1.1: 3 aprovados e 2 reprovados. As duas falhas são **do script de teste**, não do app: numa instalação nova o app abre o onboarding ("Pular"), e o teste espera a tela de login (registro TDEF-01).
6. **Medições de desempenho em host.** CT-NF-01 mediu o processamento local no computador de desenvolvimento (p95 = 2,6 ms); é um indicativo, não substitui a medição no dispositivo de referência.
7. **Interferências na campanha em dispositivo.** (a) O app chama `Permission.notification.request()` antes do `runApp` e fica parado no diálogo do sistema; como o `flutter test` reinstala o app a cada execução, foi criado um auxiliar que concede as permissões por `adb` assim que o pacote é instalado. (b) O celular foi usado durante algumas execuções (outro app em primeiro plano), o que congela o teste; essas execuções foram descartadas e o foco passou a ser registrado a cada 10 s. (c) Simuladores de barqueiro de tentativas abortadas continuaram ativos e gravaram no mesmo documento durante a sessão válida do passageiro; por isso a latência considera apenas os valores gravados pela execução válida (44 de 158), e a notificação de saída do porto (CT-GEO-09) não foi avaliada em dispositivo. (d) Na sessão do passageiro, a etapa final (CT-SEG-09) travou após nova troca de aplicativo e foi transferida para a sessão do barqueiro.
8. **Sessão do barqueiro concluída fora do teste automatizado.** Durante a janela offline o celular voltou à tela inicial (15:21) e o teste de interface congelou; depois o cabo USB foi desconectado, o que encerrou o processo do teste. O serviço de rastreamento continuou gravando normalmente. Por isso a religação da rede (16:13:38), a observação da sincronização, a comparação SQLite × Firestore, o encerramento da viagem e o logout foram feitos pelo PC com `adb` (`run-as`, `uiautomator`, `input tap`) e scripts em `testes/dispositivo/`. Para encerrar a viagem foi instalado por cima um build normal do app (`adb install -r`, mesma assinatura, dados preservados), já que o build de teste depende do executor de testes.
9. **Ajustes nos scripts de teste.** Durante a campanha foram corrigidos seletores do próprio teste (tipo genérico do `DropdownButtonFormField`, campos duplicados durante transições de tela, espera pelo `tripId`). Nenhum resultado esperado foi alterado.

### 4.3 Execução em dispositivo (v1.1)

**Ambiente:** Moto G54 5G, Android 15/API 35, conectado por USB; app instalado pelo `flutter test` (build debug) a cada sessão; Firebase `fir-capdex` com as contas `qa.barqueiro@teste.example` e `qa.passageiro@teste.example` e os documentos `qa-*` criados por `testes/dispositivo/sim.mjs setup`. Relógio do celular 867 ms à frente do PC (mediana de 5 medições), descontado nas latências.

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
| CT-AUT-01 | Cadastrar passageiro com dados válidos | Aprovado | I, U, W | auth_repository_test.dart, auth_screens_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-02 | Cadastrar barqueiro com dados válidos | Aprovado | I, U, W | auth_repository_test.dart, auth_screens_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-03 | Bloquear CPF inválido ou repetido | Reprovado | U, W | auth_repository_test.dart, auth_screens_test.dart, validators_ct_test.dart | DEF-09 |
| CT-AUT-04 | Login válido carrega o perfil correto | Aprovado | I, U | auth_repository_test.dart, passageiro_dispositivo_test.dart | — |
| CT-AUT-05 | Login inválido e sessão expirada não concedem acesso nem vazam informação | Reprovado | I, U, W | auth_repository_test.dart, auth_screens_test.dart, passageiro_dispositivo_test.dart | DEF-13 |
| CT-AUT-06 | Logout encerra a sessão | Aprovado parcial | U | auth_repository_test.dart | — |
| CT-AUT-07 | Sessão persistida ao reabrir o app | Aprovado parcial | U | auth_repository_test.dart | — |
| CT-AUT-08 | Validar senha e confirmação nos limites | Aprovado | U, W | auth_screens_test.dart, validators_ct_test.dart | — |
| CT-AUT-09 | Validar nome com dois termos | Aprovado | U | validators_ct_test.dart | — |
| CT-AUT-10 | Validar formato de e-mail | Aprovado | U | validators_ct_test.dart | — |
| CT-AUT-11 | Login com Google | Bloqueado | — | — | — |
| CT-AUT-12 | Consultar perfil sem expor credenciais | Reprovado | S | passageiro_dispositivo_test.dart | DEF-19 |
| CT-EMB-01 | Cadastrar embarcação válida vinculada ao dono | Aprovado parcial | U | modelos_ct_test.dart | — |
| CT-EMB-02 | Impedir que outro UID edite a embarcação | Reprovado | R | rules.test.mjs | DEF-01 |
| CT-EMB-03 | Listar somente as embarcações ativas do barqueiro | Aprovado | I | barqueiro_dispositivo_test.dart | — |
| CT-EMB-04 | Editar a própria embarcação | Aprovado parcial | R | rules.test.mjs | — |
| CT-EMB-05 | Cadastrar e selecionar rota válida para a viagem | Aprovado | I | barqueiro_dispositivo_test.dart | — |
| CT-EMB-06 | Enviar ou substituir foto da embarcação | Reprovado | R | rules.test.mjs | DEF-02 |
| CT-EMB-07 | Rejeitar capacidade e campos inválidos no formulário | Reprovado | W | auth_screens_test.dart | DEF-17 |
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
| CT-SEG-01 | Impedir leitura/escrita de dados privados de outro usuário | Reprovado | R | rules.test.mjs | DEF-01 |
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
| CT-UI-01 | Erro identifica o campo e orienta | Aprovado | W | auth_screens_test.dart | — |
| CT-UI-02 | Estados online/offline, rastreando e pendente distinguíveis | Reprovado | S | barqueiro_dispositivo_test.dart | DEF-04 |
| CT-UI-03 | Rótulos semânticos, alvos e contraste | Reprovado | W | auth_screens_test.dart | DEF-14, DEF-15 |
| CT-UI-04 | Textos e unidades em pt-BR | Reprovado | U | geofence_service_test.dart | DEF-18 |
| CT-UI-05 | Tela compacta com fonte ampliada | Reprovado | W | auth_screens_test.dart | DEF-16 |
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

Severidade conforme a seção 12.2 do PT-ATD-001. Todos os defeitos estão no estado **Novo** e aguardam triagem.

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
| OBS-05 | 6 avisos do analisador em `lib/` (2 `invalid_use_of_protected_member` em `trip_calendar_screen.dart`, 1 `unawaited_return_in_try_block` em `local_database.dart:141`, imports e variável não usados). Não bloqueiam RNF-MAN-01. | PROC-03 |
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
| Taxa de aprovação dos testes automatizados no computador | aprovados ÷ executados | 235 ÷ 267 = **88,0 %** |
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
| Taxa de reabertura | reabertos ÷ retestados | não aplicável (sem reteste nesta iteração) |

**Medições em dispositivo:** atualização ao passageiro p50 124 ms / p95 284 ms (n = 44); primeiro envio após reconexão 1,9 s e fila de ~715 pontos esvaziada em ~12 min; início do rastreamento 3,5 s; cadastro 2,0–2,7 s; login 4,1 s; 13 pontos gravados no primeiro minuto de viagem (um a cada ≈ 5 s).

**Medições de desempenho (host, indicativas):** processamento local de um ponto (Kalman + SQLite) p95 = 2,6 ms (n = 60; limite 2 s); consulta do lote com 5.000 pendentes < 1 ms; início da sincronização após reconexão simulada < 1 s (limite 30 s).

---

## 8. Avaliação frente aos critérios de saída

| Critério (PT-ATD-001, seção 5.6) | Situação | Atendido |
|---|---|---|
| 100 % dos casos executados ou formalmente justificados | 24 bloqueados, justificados (seção 5.1); execução pendente | Não |
| 100 % dos requisitos cobertos | 100 % planejado; 89,3 % exercitado | Parcial |
| ≥ 95 % de aprovação geral | 71,6 % | Não |
| 100 % dos casos críticos aprovados | 72,5 % dos executados; 5 críticos bloqueados | Não |
| Nenhum defeito crítico ou alto aberto | 1 crítico e 5 altos abertos | Não |
| Regressão automatizada 100 % aprovada | 24 testes Flutter e 8 de regras reprovam (refletem defeitos) | Não |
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
| 1 | Implantar regras Firestore/Storage de menor privilégio (Apêndice B) e manter a suíte `testes/firebase_rules` na regressão | DEF-01, DEF-02 | Baixo — regras e testes prontos |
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

1. Corrigir DEF-01, DEF-11 e DEF-12 e reexecutar a regressão automatizada (meta: 0 falhas em PROC-01/02/03) e as sessões em dispositivo.
2. Criar um projeto Firebase exclusivo de teste (PP-03), para que as sessões em dispositivo não dependam do projeto do app.
3. Executar os roteiros ainda bloqueados: negar/revogar permissão, segunda viagem e tela bloqueada (PROC-05), sessão de 2 h e inicialização a frio (PROC-10) e matriz de APIs 24/30/33/34 (PROC-04).
4. Executar PROC-12 com dois passageiros e dois barqueiros e aplicar o SUS.
5. Emitir nova versão deste relatório com os casos bloqueados executados e os defeitos retestados.

---

## Apêndice A — Saídas resumidas

**Flutter (PROC-01):** `00:48 +225 -24: Some tests failed.` — lista completa em `testes/resultados/flutter_test_saida.txt`.

**Regras vigentes (PROC-02):** `tests 18 · pass 10 · fail 8` — falhas: CT-SEG-01 (leitura de perfil alheio), CT-SEG-08, CT-HCH-10 (escrita), CT-EMB-02, CT-EMB-06, CT-HCH-04 (leitura e escrita), CT-AGE-02.

**Análise estática (PROC-03):** `103 issues found` — 0 *error*, 7 *warning* (6 em `lib/`, 1 em teste existente), 96 *info*.

**Medições impressas pela suíte:**

```
CT-NF-01 p95 = 2.60 ms (n=60, host)
CT-NF-06 inserção 5000 = 10562 ms; consulta lote = 0 ms
```

## Apêndice B — Proposta de regras e verificação

Arquivos: `testes/firebase_rules/firestore.rules.proposta` e `storage.rules.proposta`. Princípios: perfil (com CPF) legível e gravável apenas pelo próprio usuário; embarcações, rotas e agendas legíveis por autenticados e graváveis só pelo dono, sem troca de `ownerId` e sem exclusão de agendas; pontos, metadados e posição ao vivo graváveis só pelo próprio usuário e legíveis por autenticados (acompanhamento); conversas restritas aos dois UIDs do `chatId`, com `senderId` igual ao autor; fotos em `boat_images/{boatId}.jpg` graváveis somente pelo dono da embarcação (consulta cruzada ao Firestore), imagem de até 5 MB.

Resultado com `RULES=proposta npm test`: **18 de 18 aprovados**, incluindo os testes positivos (dono edita a própria embarcação, participante lê a conversa, dono cancela a própria agenda e envia foto). Antes da implantação, as regras devem ser revisadas contra todas as consultas do app (por exemplo, a lista de conversas filtrada por `participants`).

## Apêndice C — Arquivos produzidos

| Caminho | Conteúdo |
|---|---|
| `testes/unit_test/helpers/test_env.dart` | Substitutos de plugins nativos |
| `testes/unit_test/**/**_test.dart` (novos) | Testes unitários e de inspeção |
| `testes/widget_test/auth_screens_test.dart` | Testes de widget |
| `testes/firebase_rules/` | Testes de regras, configuração do emulador e regras propostas |
| `testes/ferramentas/consolidar_resultados.py` | Consolidação por caso |
| `testes/resultados/` | Saídas brutas, JSON, JUnit e resumo da execução |
| `testes/README.md` | Instruções de execução |
| `pubspec.yaml` | Dependência de desenvolvimento `sqflite_common_ffi` |
| `testes/integration_test/qa_helpers.dart`, `passageiro_dispositivo_test.dart`, `barqueiro_dispositivo_test.dart` (v1.1) | Sessões automatizadas em dispositivo |
| `integration_test/*.dart` (v1.1) | Pontos de entrada exigidos pelo Flutter para rodar no aparelho |
| `testes/dispositivo/` (v1.1) | Simulador de barqueiro, orquestradores, auxiliar de permissões e limpeza do Firebase |
| `testes/ferramentas/aplicar_resultados_dispositivo.py` (v1.1) | Aplica os resultados de dispositivo à tabela de casos |
| `testes/resultados/dispositivo_*` (v1.1) | Saídas das sessões, notificações, rede, foco, latência e inspeção do APK |
