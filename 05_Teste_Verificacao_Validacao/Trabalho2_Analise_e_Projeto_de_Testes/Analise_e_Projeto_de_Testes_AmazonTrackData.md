# ESPECIFICAÇÃO DE ANÁLISE E PROJETO DE TESTES

## AmazonTrackData

**Identificador:** EAPT-ATD-001  
**Versão:** 1.1  
**Data:** 3 de novembro de 2026  
**Autor e responsável por QA:** João Gabriel da Silva Maciel  
**Instituição:** Universidade Federal do Amazonas — UFAM  
**Projeto:** PIBITI  
**Atividade:** Trabalho 2 — Análise e projeto dos testes de software (Graham et al., 2007)  
**Documentos de base:** Documento de Requisitos do AmazonTrackData (v1.8.3) e Plano de Testes PT-ATD-001 (v1.8.3)

---

## Controle do documento

### Histórico de revisões

| Data | Versão | Descrição | Autor |
|---|---:|---|---|
| 10/10/2026 | 1.0 | Emissão inicial da Especificação de Análise e Projeto de Testes | João Gabriel da Silva Maciel |
| 03/11/2026 | 1.1 | Revalidação da base (commit `be91ddb`, `lib/` idêntico a `c9f1978`); suíte movida para `Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite`; procedimentos PROC-01 a PROC-03 atualizados; ferramental atualizado | João Gabriel da Silva Maciel |

### Aprovações

| Papel | Nome | Data | Assinatura |
|---|---|---|---|
| Responsável pelo produto/projeto | João Gabriel da Silva Maciel |  |  |
| Gerente de testes/QA | João Gabriel da Silva Maciel |  |  |
| Responsável acadêmico | Carlos Alberto da Costa Barata |  |  |

---

## 1. Introdução

### 1.1 Objetivo

Segundo Graham et al. (2007), na atividade de **análise e projeto de testes** os objetivos gerais definidos no planejamento são transformados em **condições de teste** e **projetos de teste tangíveis**. Este documento executa essa atividade para o AmazonTrackData, a partir do Plano de Testes PT-ATD-001, e tem quatro propósitos:

1. **revisar a base de testes** — requisitos, análise de risco, arquitetura, código, regras de segurança e interfaces — registrando os problemas encontrados;
2. **identificar e descrever os casos de teste** dos 126 identificadores reservados no plano, com objetivo, pré-condições, entradas, passos e resultados esperados;
3. **estruturar os procedimentos de teste**, especificando estado inicial, condições de funcionamento, forma de fornecer entradas, coleta e avaliação dos resultados;
4. **avaliar a testabilidade dos requisitos**, indicando os que não possuem critério verificável e propondo nova redação.

O resultado é a entrada do trabalho seguinte — implementação, execução e relatório de resumo dos testes (RRT-ATD-001).

### 1.2 Escopo e versão de teste

| Item | Valor |
|---|---|
| Produto | AmazonTrackData — aplicativo Flutter (Android) e página web de distribuição |
| Versão do aplicativo | 1.0.0+1 (`pubspec.yaml`) |
| Configuração de código examinada | branch `main`, commit `c9f1978`; revalidada no commit `be91ddb` (03/11/2026) — `lib/`, `android/` e `docs/*RULES.txt` sem diferenças entre os dois commits |
| Ferramental | Flutter 3.47.9 / Dart 3.13.7; Node.js 22.23.4; JDK Temurin 21.0.13; Firebase Emulator Suite (`firebase-tools` 14) |
| Casos de teste | 126 (CT-AUT a CT-UAT), conforme seção 4.1 do PT-ATD-001 |
| Fora do escopo | itens da seção 2.3 do PT-ATD-001 (iOS/Web/Desktop operacionais, DTN entre dispositivos, pagamentos etc.) |

### 1.3 Referências

| Referência | Uso neste documento |
|---|---|
| GRAHAM, D.; VAN VEENENDAAL, E.; EVANS, I.; BLACK, R. *Foundations of Software Testing: ISTQB Certification*. London: Thomson Learning, 2007. | Definição da atividade de análise e projeto; técnicas de projeto |
| IEEE 829-2008 — *Standard for Software and System Test Documentation* | Estrutura de *Test Design*, *Test Case* e *Test Procedure Specification* |
| ISO/IEC/IEEE 29119-4:2021 — *Test techniques* | Classes de equivalência, valor-limite, tabela de decisão, transição de estados |
| ISO/IEC/IEEE 29148:2018 | Características de um requisito bem formado (avaliação de testabilidade) |
| Documento de Requisitos do AmazonTrackData v1.8.3 | Base funcional e não funcional |
| Plano de Testes PT-ATD-001 v1.8.3 | Escopo, riscos, catálogo de identificadores e critérios |
| Código-fonte em `lib/`, `android/`, `docs/*RULES.txt`, `website/` | Base estrutural para revisão e projeto caixa-branca |

### 1.4 Convenções

| Prefixo | Significado |
|---|---|
| RB-nn | Achado da revisão da base de testes |
| CDT-nn | Condição de teste (o que será verificado) |
| CT-xxx-nn | Caso de teste (como será verificado, com dados e resultado esperado) |
| PROC-nn | Procedimento de teste (sequência de execução de um grupo de casos) |
| AT-nn | Achado da avaliação de testabilidade |

**Nível/forma de execução:** **U** unitário automatizado; **W** widget automatizado; **R** regras Firebase no emulador (automatizado); **E** inspeção estática (automatizada ou manual); **I** integração em dispositivo/Firebase de teste; **S** sistema em dispositivo; **A** aceitação com usuários.  
**Prioridade:** C crítica, A alta, M média, B baixa (herdada da criticidade do PT-ATD-001, seção 4.2, quando existente).

---

## 2. Revisão da base de testes

### 2.1 Itens examinados

| Artefato | Versão/local | Uso |
|---|---|---|
| Documento de Requisitos | v1.8.3, `docs/entregaveis/` | 51 RF, 31 RNF, 15 RN, 7 RD, 8 RI, 4 casos de uso |
| Plano de Testes | PT-ATD-001 v1.8.3 | 126 identificadores, 14 riscos, critérios de saída |
| Código Flutter | `lib/` — 68 arquivos, 13.378 linhas | Componentes, fluxos e regras implementadas |
| Regras de segurança | `docs/FIRESTORE_RULES.txt`, `docs/STORAGE_RULES.txt` | Controle de acesso vigente |
| Configuração Android | `AndroidManifest.xml`, `build.gradle.kts` | Permissões, serviço em primeiro plano, assinatura |
| Diagramas | `diagramas/*.puml` | Casos de uso, classes e banco de dados |
| Página web | `website/` | Distribuição do APK (RF-DIS) |
| Testes existentes | Suíte de Gestão da Qualidade de Software (GQS): 105 testes unitários e 5 de integração, removidos da cópia de trabalho e recuperados do commit `HEAD` para `Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/gqs` | Ponto de partida e lacunas de cobertura |

### 2.2 Método

A revisão combinou **leitura técnica orientada por checklist** (completude, consistência, ambiguidade, verificabilidade e rastreabilidade — ISO/IEC/IEEE 29148) com **inspeção do código dos componentes de maior risco**, escolhidos pela análise de risco da seção 2.3. Cada achado foi classificado quanto ao efeito sobre o projeto de testes: gera caso de teste específico, altera resultado esperado ou exige esclarecimento do responsável pelo produto.

### 2.3 Análise de risco do produto aplicada ao projeto

A priorização dos casos segue a exposição (probabilidade × impacto, escala 1–5) dos riscos do PT-ATD-001, reavaliada após a inspeção do código.

| Área | Riscos do plano | P | I | Exposição | Consequência para o projeto |
|---|---|---:|---:|---:|---|
| Autorização Firebase | R-02 | 5 | 5 | 25 | Testes negativos de acesso horizontal para todas as coleções (CT-SEG, CT-EMB-02, CT-HCH-04, CT-AGE-02) |
| Persistência offline e sincronização | R-04 | 4 | 5 | 20 | Falha parcial, reinício, deduplicação, lote, concorrência (CT-OFF) |
| Rastreamento em segundo plano | R-03 | 4 | 5 | 20 | Procedimento em dispositivo com tela bloqueada e restauração (PROC-05) |
| Autenticação e cadastro | R-08 | 3 | 5 | 15 | Unicidade de CPF, usuário inativo, mensagens de erro (CT-AUT) |
| Geofencing e ETA | R-05 | 4 | 3 | 12 | Valor-limite nos raios, transição de estados, debounce (CT-GEO) |
| Assinatura e configuração | R-12, R-13 | 4 | 4 | 16 | Inspeção estática de build e segredos (CT-SEG-04, CT-SEG-11) |
| Acompanhamento pelo passageiro | R-06 | 3 | 4 | 12 | Latência p95, dado desatualizado (CT-PAS) |
| Interface e acessibilidade | — | 3 | 2 | 6 | Diretrizes WCAG automatizadas e sessão com usuários (CT-UI) |

### 2.4 Achados da revisão

| ID | Artefato | Achado | Requisitos | Efeito no projeto de testes |
|---|---|---|---|---|
| RB-01 | DR, PT, `pubspec.yaml` | O PT-ATD-001 referencia "Documento de Requisitos versão 1.0", mas a capa do documento é 1.8.3; o aplicativo é 1.0.0+1. A baseline de referência é ambígua. | — | Este documento fixa DR v1.8.3 e app 1.0.0+1 como base; registrar correção no PT. |
| RB-02 | `geofence_provider.dart`, `map_screen.dart`, `offline_sync_service.dart` | Existem duas filas offline: SQLite (usada pelo rastreamento) e SharedPreferences (`OfflineSyncService`). O indicador de pendentes do mapa lê a fila SharedPreferences, mas `savePoint` não é chamado em nenhum fluxo — o indicador tende a mostrar sempre 0. | RF-OFF-06, RNF-USA-05 | Caso CT-OFF-09 compara o indicador com a fila SQLite real. |
| RB-03 | `background_tracking_service.dart`, `location_provider.dart` | A sincronização da fila SQLite ocorre apenas no isolate de background enquanto há viagem ativa; `syncOfflineLocationsProvider` não é usado. Pontos pendentes ao encerrar a viagem só sobem na viagem seguinte. | RF-OFF-03, UC-04 | Passo específico no PROC-06 (reconectar após encerrar a viagem). |
| RB-04 | `offline_sync_service.dart` | `_syncPending` carrega a fila, envia o lote e persiste a cópia carregada no início; um `savePoint` concorrente é sobrescrito. | RNF-CON-01, RN-08 | Caso CT-OFF-11 (ponto salvo durante envio lento). |
| RB-05 | `geofence_service.dart` | O *debounce* de 3 min é único por porto para todos os estados; não há histerese entre zonas. A saída do porto passa pela zona de aproximação e dispara "Aproximando-se do Porto". | RF-GEO-02, RF-GEO-03, RF-GEO-04 | Casos CT-GEO-03, CT-GEO-04 e CT-GEO-09 com sequências de posições. |
| RB-06 | `location_model.dart` | `copyWith` não repassa `boatId`; `props` do Equatable omite `boatId`. | RN-06, RD-01 | Caso CT-RAS-12. |
| RB-07 | `local_database.dart`, `background_tracking_service.dart` | Nenhuma validação de latitude, longitude ou precisão antes da gravação. | RD-02, RD-04 | Caso CT-RAS-11 com valores fora dos limites. |
| RB-08 | `auth_repository.dart` | O cadastro não verifica unicidade do CPF, não verifica `isActive` no login e não desfaz a credencial quando o perfil não é persistido. | UC-01, RN-14 | Casos CT-AUT-03 e CT-SEG-05; esclarecimento sobre "operação revertida/recuperável" (AT-03). |
| RB-09 | `auth_repository.dart:38` | `debugPrint` registra `user.toMap()` com CPF; `debugPrint` também imprime em build release. | RNF-SEG-03 | Caso CT-SEG-03 (inspeção automatizada). |
| RB-10 | `firebase_storage_datasource.dart`, `STORAGE_RULES.txt` | O app grava fotos em `boat_images/{boatId}.jpg`, mas a regra só libera `imagens_embarcacoes/**`. | RF-EMB-04, RI-03 | Caso CT-EMB-06 no emulador de Storage. |
| RB-11 | `FIRESTORE_RULES.txt` | Leitura e escrita globais para qualquer usuário autenticado (já registrado em P-04/R-02). | RNF-SEG-02, RNF-SEG-05 | Suíte negativa de regras (PROC-02). |
| RB-12 | `build.gradle.kts` | Release assinado com a chave de depuração (P-07/R-12). | RNF-SEG-07 | Caso CT-SEG-11. |
| RB-13 | `login_screen.dart`, `signup_screen.dart` | Erros exibidos com `e.toString()`, o que mostra a estrutura interna `Failure(message: …, code: …)`. | RI-01, RNF-USA-03 | Caso CT-AUT-05 em nível de widget. |
| RB-14 | `router_config.dart` | O roteador não possui guarda (`redirect`) de autenticação; a proteção depende da tela inicial e das regras do backend. | RNF-SEG-01 | Caso CT-SEG-09 (navegação após logout). |
| RB-15 | PT-ATD-001, seção 4.2 | A lista de casos críticos tem lacunas de numeração (p. ex. CT-EMB-03/04, CT-HCH-02) e os demais 81 casos não estão descritos. | — | Resolvido na seção 4 deste documento. |
| RB-16 | `geofence_service.dart`, `boat_provider.dart` | Números formatados no padrão en-US ("1.5 km", "18.0 km/h"). | RI-08 | Caso CT-UI-04. |
| RB-17 | `location_provider.dart` | Posições com mais de 120 s são **ocultadas** do mapa, não sinalizadas. RN-15 é atendida, mas RF-PAS-03 pede que "dados antigos sejam identificados". | RF-PAS-03, RN-15 | Esclarecimento (AT-07); CT-PAS-03 avalia ambas as leituras. |
| RB-18 | `local_database.dart:141` | `getAllUnsynced` retorna um `Future` sem `await` dentro do `try`; exceções escapam do tratamento (aviso do analisador). | RNF-CON-03 | Registrado para a análise estática (CT de PROC-03). |

---

## 3. Análise: condições de teste

### 3.1 Técnicas de projeto aplicadas

| Técnica (ISO/IEC/IEEE 29119-4) | Aplicação |
|---|---|
| Partição de equivalência | CPF, e-mail, nome, senha, capacidade, perfil, coordenadas |
| Análise de valor-limite | Senha 5/6/7; raios 249/250/251 m e 1199/1200/1201 m; velocidade 0,49/0,50 m/s; lote 49/50/51; latitude ±90 e longitude ±180 |
| Transição de estados | Geofence por porto; sessão de rastreamento; item da fila offline |
| Tabela de decisão | Autorização (ator × recurso × operação); conectividade × fila |
| Teste baseado em risco | Ordem de projeto e de execução (seção 2.3) |
| Injeção de falhas | Firestore indisponível, envio lento, exceção no envio, registro corrompido, encerramento do processo |
| Diretrizes automatizadas | Alvo de toque, rótulo semântico e contraste (WCAG 2.1 AA) |

### 3.2 Partições de equivalência e valores-limite

**Cadastro e autenticação**

| Campo | Classes válidas | Classes inválidas | Valores-limite / representantes |
|---|---|---|---|
| CPF (RN-02) | 11 dígitos com DVs corretos, com ou sem máscara | vazio; ≠ 11 dígitos; DV1 errado; DV2 errado; todos iguais; letras; já cadastrado | 529.982.247-25 e 111.444.777-35 (válidos); 52998224715; 52998224726; 00000000000; 10 e 12 dígitos |
| Senha (RN-03) | ≥ 6 caracteres | vazia; < 6 | 5, 6, 7 caracteres |
| Confirmação | idêntica à senha | vazia; divergente | "abcdef" × "abcdeg" |
| Nome (RN-04) | ≥ 2 termos | vazio; 1 termo; só espaços | "Maria"; "Maria Silva"; "  Maria    Silva  " |
| E-mail | usuário@domínio.tld (tld ≥ 2) | vazio; sem @; sem tld; tld de 1 letra; com espaço | a@b.c; a@b; joao.maciel+qa@ufam.edu.br |
| Perfil (RF-AUT-02) | passageiro; barqueiro | não selecionado | — |
| Capacidade (RF-EMB-01) | inteiro > 0 | vazio; não numérico; zero; negativo | "abc"; "-5"; "0"; "1"; "120" |

**Dados de localização e geofencing**

| Variável | Classes válidas | Classes inválidas | Valores-limite |
|---|---|---|---|
| Latitude (RD-02) | [-90, 90] | < -90; > 90 | -90,5; -90; 90; 95 |
| Longitude (RD-02) | [-180, 180] | < -180; > 180 | -180; 180; 181 |
| Precisão (RD-04) | ≥ 0 m | negativa | -1; 0; 8 |
| Distância ao porto (porto 1: atracação 250 m, aproximação 1200 m) | atracado ≤ 250; aproximando (250, 1200]; fora > 1200 | — | 0; 249; 251; 1199; 1201; 5000 |
| Velocidade para ETA (RN-12) | ≥ 0,5 m/s → ETA calculado | < 0,5 m/s → ETA indisponível | 0; 0,49; 0,50; 5,0 |
| Tamanho da fila (RF-OFF-05) | — | — | 0, 1, 49, 50, 51, 500, 5.000 |

### 3.3 Modelos de transição de estados

**Geofence (por porto)** — estados: F = fora da zona, P = aproximando, A = atracado.

| Origem → destino | Evento (distância d) | Notificação esperada | Observação |
|---|---|---|---|
| F → P | d cruza 1200 m para dentro | "Aproximando-se do Porto" | uma única vez (CT-GEO-02) |
| P → A | d cruza 250 m para dentro | "Atracado no Porto" | não pode ser suprimida pela notificação anterior (CT-GEO-03) |
| F → A | salto direto (GPS esparso) | "Atracado no Porto" | — |
| A → P → F | saída do porto | "Saiu do Porto" | a passagem por P na saída não deve anunciar aproximação (CT-GEO-09) |
| P ↔ F repetido | ruído de ±5 m no limite | no máximo 1 notificação; estado estável | debounce e histerese (CT-GEO-04) |
| qualquer | notificações desativadas | nenhuma | estado atualizado; reset ao desativar (CT-GEO-08, CT-PAS-05) |

**Sessão de rastreamento** — Inativa → Ativa (iniciar) → Encerrada (encerrar); Ativa → Ativa restaurada (recriação da interface ou reinício do serviço, sem novo `tripId`); Ativa + "iniciar" → rejeitado/redirecionado (CT-RAS-04, CT-RAS-07).

**Item da fila offline** — Pendente → Enviando → Confirmado (removido); Enviando → Pendente (falha ou exceção); Pendente + reinício → Pendente (persistido); Pendente + reinserção do mesmo ID → Pendente único.

### 3.4 Tabela de decisão de autorização

| Recurso / operação | Proprietário ou participante | Outro usuário autenticado | Não autenticado |
|---|---|---|---|
| `users/{uid}` ler (contém CPF) | permitir | **negar** | negar |
| `users/{uid}` alterar `userType`/`isActive` | permitir (próprio) | **negar** | negar |
| `boats/{id}` editar | permitir | **negar** | negar |
| `boat_images/{boatId}.jpg` enviar | permitir | **negar** | negar |
| `locations/{uid}/tracks` gravar | permitir (próprio) | **negar** | negar |
| `locations/{uid}/tracks` ler | permitir | permitir (acompanhamento) | negar |
| `chats/{a_b}/messages` ler/gravar | permitir (participantes) | **negar** | negar |
| `scheduledTrips/{id}` cancelar | permitir | **negar** | negar |
| caminho fora do esquema (Storage) | negar | negar | negar |

### 3.5 Tabela de decisão de conectividade e sincronização

| Condição | R1 | R2 | R3 | R4 | R5 |
|---|---|---|---|---|---|
| Há pontos pendentes | S | S | S | S | N |
| Transição de rede | offline→online | online→online (Wi-Fi→móvel) | online→offline | offline→online | offline→online |
| Servidor confirma todos | S | — | — | parcial | — |
| **Ação esperada** | iniciar sync em ≤ 30 s e esvaziar fila | não reenviar | manter fila | remover só confirmados | nenhuma ação |

### 3.6 Condições de teste

| ID | Condição de teste | Requisitos | Técnica | Casos |
|---|---|---|---|---|
| CDT-01 | Cadastro válido para cada perfil cria credencial e perfil coerentes | RF-AUT-01, RF-AUT-02 | Partição | CT-AUT-01, CT-AUT-02 |
| CDT-02 | Entradas inválidas de cadastro são bloqueadas com mensagem por campo | RF-AUT-03, RN-02..04, RNF-USA-03 | Partição, limite | CT-AUT-03, CT-AUT-08..10, CT-UI-01 |
| CDT-03 | CPF e e-mail já utilizados são recusados | UC-01 | Partição | CT-AUT-03 |
| CDT-04 | Login válido, inválido, sessão persistida e logout | RF-AUT-04, RF-AUT-06, RF-AUT-07 | Transição de estados | CT-AUT-04..07 |
| CDT-05 | Login Google e consulta de perfil | RF-AUT-05, RF-PER-01 | Partição | CT-AUT-11, CT-AUT-12 |
| CDT-06 | Usuário inativo não inicia operação protegida | RN-14 | Tabela de decisão | CT-SEG-05 |
| CDT-07 | Embarcação vinculada ao dono; somente o dono altera | RF-EMB-01..03, RN-05 | Tabela de decisão | CT-EMB-01..04, CT-EMB-09 |
| CDT-08 | Foto aceita no caminho usado pelo app e restrita ao dono | RF-EMB-04, RI-03 | Tabela de decisão | CT-EMB-06, CT-SEG-06, CT-SEG-07 |
| CDT-09 | Formulário de embarcação rejeita capacidade inválida | RF-EMB-01 | Partição, limite | CT-EMB-07 |
| CDT-10 | Rotas exibem origem, destino e paradas e são selecionáveis | RF-ROT-01..03 | Partição | CT-EMB-05, CT-EMB-08, CT-EMB-10 |
| CDT-11 | Permissões de localização concedidas, negadas e revogadas | RF-RAS-01, RI-04 | Tabela de decisão | CT-RAS-01, CT-RAS-02 |
| CDT-12 | Ponto GPS completo, válido, ordenável e vinculado a viagem e embarcação | RF-RAS-03, RN-07, RN-10, RD-01..04 | Partição, limite | CT-RAS-03, CT-RAS-11, CT-RAS-12 |
| CDT-13 | Ciclo de vida da sessão: iniciar, impedir duplicata, encerrar, restaurar | RF-RAS-02, RF-RAS-05, RF-RAS-07, RF-RAS-09 | Transição de estados | CT-RAS-01, CT-RAS-04, CT-RAS-05, CT-RAS-07 |
| CDT-14 | Captura contínua em segundo plano e tela bloqueada | RF-RAS-08 | Teste de sistema | CT-RAS-06 |
| CDT-15 | Mapa exibe posição e trilha sem bloquear a interface | RF-RAS-04 | Teste de sistema | CT-RAS-09 |
| CDT-16 | Resumo de viagem consistente com os pontos | RF-RAS-06, RF-HIS-02 | Oráculo calculado | CT-RAS-08, CT-RAS-10, CT-HCH-02 |
| CDT-17 | Pontos preservados sem rede e após reinício | RF-OFF-01, RNF-CON-01, RNF-CON-04 | Injeção de falhas | CT-OFF-01, CT-OFF-02, CT-OFF-12 |
| CDT-18 | Sincronização automática ao reconectar, com remoção apenas dos confirmados | RF-OFF-03, RF-OFF-04, RN-08, RNF-DES-04 | Tabela de decisão | CT-OFF-03, CT-OFF-04, CT-OFF-10, CT-NF-05 |
| CDT-19 | FIFO, deduplicação e lote máximo de 50 | RF-OFF-02, RF-OFF-05, RN-09, RD-07 | Limite | CT-OFF-05, CT-OFF-07, CT-OFF-08 |
| CDT-20 | Indicador de pendentes corresponde à fila real | RF-OFF-06, RNF-USA-05 | Comparação de fontes | CT-OFF-09 |
| CDT-21 | Alternância de rede e concorrência não perdem nem duplicam pontos | RNF-COM-03, RNF-CON-02, RI-07 | Injeção de falhas | CT-OFF-06, CT-OFF-11, CT-NF-08 |
| CDT-22 | Estados de geofence corretos nos limites dos 13 portos | RF-GEO-01, RF-GEO-02 | Limite, transição | CT-GEO-01, CT-GEO-07 |
| CDT-23 | Notificações de aproximação, atracação e saída sem spam | RF-GEO-03, RF-GEO-04, RI-06 | Transição de estados | CT-GEO-02..04, CT-GEO-08..10 |
| CDT-24 | ETA calculado acima de 0,5 m/s e indisponível abaixo | RF-GEO-05, RN-12 | Limite | CT-GEO-05, CT-GEO-06 |
| CDT-25 | Passageiro lista, seleciona e acompanha embarcação com atualização e indicadores | RF-PAS-01..04 | Teste de sistema | CT-PAS-01..04, CT-PAS-06..08 |
| CDT-26 | Dados desatualizados não aparecem como tempo real | RN-15 | Partição temporal | CT-PAS-03 |
| CDT-27 | Alertas de acompanhamento ativáveis/desativáveis | RF-PAS-05 | Transição | CT-PAS-05 |
| CDT-28 | Histórico do usuário, ordenado e tolerante a dados ausentes | RF-HIS-01, RF-HIS-02 | Partição | CT-HCH-01, CT-HCH-08, CT-HCH-09 |
| CDT-29 | Mensagens persistidas uma vez e acessíveis só aos participantes | RF-CHAT-01..03 | Tabela de decisão | CT-HCH-03..07 |
| CDT-30 | Agenda criada, consultada, classificada e cancelada pelo dono | RF-AGE-01..04 | Partição, decisão | CT-AGE-01..08 |
| CDT-31 | Controle de acesso horizontal e anônimo no backend | RNF-SEG-01, RNF-SEG-02, RNF-SEG-05, RN-13 | Tabela de decisão | CT-SEG-01, CT-SEG-02, CT-SEG-08, CT-HCH-10 |
| CDT-32 | Logs, APK, assinatura e transporte sem exposição | RNF-SEG-03, RNF-SEG-04, RNF-SEG-07 | Inspeção | CT-SEG-03, CT-SEG-04, CT-SEG-11, CT-SEG-12 |
| CDT-33 | Finalidade da localização informada antes da permissão | RNF-SEG-06 | Inspeção, sistema | CT-SEG-10 |
| CDT-34 | Acessibilidade, layout e idioma | RNF-USA-03..05, RNF-COM-02, RI-08 | Diretrizes, partição | CT-UI-01..05, CT-UI-08 |
| CDT-35 | Eficácia e satisfação dos usuários | RNF-USA-01, RNF-USA-02 | Aceitação | CT-UI-06, CT-UI-07, CT-UAT-01..06 |
| CDT-36 | Tempos de resposta e estabilidade | RNF-DES-01..06, RNF-CON-05 | Medição p95 | CT-NF-01..10 |
| CDT-37 | Instalação e execução na matriz Android | RNF-COM-01, RNF-COM-04 | Combinatório | CT-COM-01..06 |
| CDT-38 | Página web legível e download do APK versionado | RF-DIS-01, RF-DIS-02 | Inspeção, sistema | CT-COM-07, CT-COM-08 |
| CDT-39 | Código sem erros de análise estática | RNF-MAN-01, RNF-MAN-04 | Inspeção | PROC-03 |

---

## 4. Projeto dos casos de teste

### 4.1 Estrutura do caso de teste

Cada caso possui: identificador; objetivo; requisitos; pré-condições; entradas e passos; resultado esperado; nível/procedimento; prioridade. Os campos de execução (versão, executor, data, resultado obtido, estado, evidência e defeitos) são registrados no Relatório de Resumo de Testes RRT-ATD-001. A massa de dados está na seção 8; contas: **A** barqueiro proprietário, **B** passageiro, **C** terceiro autenticado ("atacante").

### 4.2 Autenticação e perfil (CT-AUT)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-AUT-01 | Cadastrar passageiro com dados válidos | RF-AUT-01, RF-AUT-02 | App na tela de cadastro; e-mail não usado | Nome "Maria da Silva", e-mail novo, CPF 529.982.247-25, senha/confirmação "senha123", perfil Passageiro → Cadastrar | Credencial criada; perfil `passageiro`, `isActive=true`, CPF só dígitos; retorno ao login | W, U, I / PROC-01, PROC-04 | A |
| CT-AUT-02 | Cadastrar barqueiro com dados válidos | RF-AUT-01, RF-AUT-02 | Idem | Idem com CPF 111.444.777-35 e perfil Barqueiro; após login | Perfil `barqueiro`; login direciona ao mapa do barqueiro | W, U, I / PROC-01, PROC-04 | A |
| CT-AUT-03 | Bloquear CPF inválido ou repetido | RF-AUT-03, RN-02, UC-01 | Conta existente com CPF 529.982.247-25 | (a) CPF 123.456.789-00; (b) novo cadastro com e-mail diferente e o mesmo CPF; (c) e-mail repetido | (a) "CPF inválido" sem envio; (b) cadastro recusado; (c) recusado pelo provedor | W, U / PROC-01 | A |
| CT-AUT-04 | Login válido carrega o perfil correto | RF-AUT-04 | Conta barqueiro ativa, sessão encerrada | E-mail e senha corretos → Entrar | Sessão iniciada; perfil barqueiro carregado; UID corrente igual ao do perfil | U, I / PROC-01, PROC-04 | C |
| CT-AUT-05 | Login inválido e sessão expirada não concedem acesso nem vazam informação | RF-AUT-04, RI-01, RNF-USA-03 | Conta existente | (a) senha errada; (b) token expirado/revogado no console | Acesso negado; mensagem em português, sem código interno nem distinção "usuário inexistente"/"senha errada" | W, U, I / PROC-01, PROC-04 | C |
| CT-AUT-06 | Logout encerra a sessão | RF-AUT-07 | Usuário logado | Perfil → Sair | UID corrente nulo; perfil não recuperável; retorno à autenticação | U, S / PROC-01, PROC-04 | A |
| CT-AUT-07 | Sessão persistida ao reabrir o app | RF-AUT-06 | Usuário logado | Encerrar e reabrir o app | Usuário direcionado à área do seu perfil sem novo login | U, S / PROC-01, PROC-04 | A |
| CT-AUT-08 | Validar senha e confirmação nos limites | RN-03, RF-AUT-03 | Tela de cadastro | Senhas de 5, 6 e 7 caracteres; confirmação divergente | 5 rejeitada; 6 e 7 aceitas; divergência → "As senhas não coincidem" | U, W / PROC-01 | M |
| CT-AUT-09 | Validar nome com dois termos | RN-04 | — | "Maria"; "Maria Silva"; "  Maria    Silva  "; "     " | 1 termo e só espaços rejeitados; demais aceitos | U / PROC-01 | M |
| CT-AUT-10 | Validar formato de e-mail | RF-AUT-03 | — | Representantes da seção 3.2 | Válidos aceitos; inválidos com mensagem | U / PROC-01 | M |
| CT-AUT-11 | Login com Google | RF-AUT-05 | Provedor Google habilitado no projeto de teste | Entrar com Google (1ª vez e 2ª vez) | Perfil criado na 1ª vez e recuperado na 2ª, sem duplicação | I / PROC-04 | M |
| CT-AUT-12 | Consultar perfil sem expor credenciais | RF-PER-01 | Usuário logado | Abrir Perfil | Nome, e-mail, tipo e CPF mascarado; nenhuma senha/token exibido | S / PROC-04 | M |

### 4.3 Embarcações e rotas (CT-EMB)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-EMB-01 | Cadastrar embarcação válida vinculada ao dono | RF-EMB-01 | Barqueiro A logado | Nome "Comandante Silva", tipo "Lancha", capacidade 120 → Salvar | Documento com `ownerId`=UID de A e `isActive=true` | U, I / PROC-01, PROC-04 | A |
| CT-EMB-02 | Impedir que outro UID edite a embarcação | RN-05, RF-EMB-03 | Embarcação de A no emulador | C executa `update` em `boats/boat-a` | Operação negada pelas regras | R / PROC-02 | C |
| CT-EMB-03 | Listar somente as embarcações ativas do barqueiro | RF-EMB-02 | A com 2 ativas e 1 desativada; C com 1 | A abre "Minhas embarcações" | Exibe as 2 ativas de A | I / PROC-04 | A |
| CT-EMB-04 | Editar a própria embarcação | RF-EMB-03 | Embarcação de A | A altera o nome e salva | Alteração persistida | R, I / PROC-02, PROC-04 | A |
| CT-EMB-05 | Cadastrar e selecionar rota válida para a viagem | RF-ROT-02, RF-ROT-03 | A com embarcação | Cadastrar rota Itacoatiara → Manaus com paradas; selecioná-la ao iniciar a viagem | `tripMeta` registra embarcação, origem, destino e paradas corretas | I / PROC-05 | A |
| CT-EMB-06 | Enviar ou substituir foto da embarcação | RF-EMB-04, RI-03 | Embarcação de A | A envia JPEG para o caminho usado pelo app (`boat_images/boat-a.jpg`) | Upload permitido; URL vinculada ao registro | R, I / PROC-02, PROC-04 | M |
| CT-EMB-07 | Rejeitar capacidade e campos inválidos no formulário | RF-EMB-01 | Formulário de embarcação | (a) campos vazios; (b) capacidade "abc"; (c) "-5" | Mensagens por campo; salvamento não iniciado | W / PROC-01 | M |
| CT-EMB-08 | Consultar rota com origem, destino e paradas | RF-ROT-01 | Rota cadastrada | Abrir a lista de rotas | Rota ativa exibida com origem, destino, paradas e duração | U, S / PROC-01, PROC-04 | M |
| CT-EMB-09 | Desativar embarcação sem apagar histórico | RF-EMB-02 | Embarcação com viagens | A remove a embarcação | `isActive=false`; não aparece na lista; viagens permanecem | I / PROC-04 | B |
| CT-EMB-10 | Documentos incompletos não geram IDs nulos | RD-01 | — | Desserializar documento sem `id`/`ownerId` | Campos obrigatórios não nulos (vazios) | U / PROC-01 | B |

### 4.4 Rastreamento e viagem (CT-RAS)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-RAS-01 | Conceder localização e iniciar viagem | RF-RAS-01, RF-RAS-02 | Barqueiro com embarcação e rota | Conceder "durante o uso" e "sempre" → Iniciar | `tripId` criado; estado "rastreamento ativo"; notificação persistente | S / PROC-05 | C |
| CT-RAS-02 | Negar ou revogar localização | RF-RAS-01, RI-04 | Idem | (a) negar; (b) revogar durante a viagem; (c) GPS desligado | Orientação ao usuário; sem encerramento abrupto | S / PROC-05 | A |
| CT-RAS-03 | Capturar ponto GPS válido | RF-RAS-03, RN-07, RN-10 | Viagem ativa | Ponto com lat/lon, velocidade, precisão, altitude, direção | Persistido com usuário, viagem, embarcação, unidades (m/s, m) e timestamp; ID `uid_timestamp` | U, S / PROC-01, PROC-05 | C |
| CT-RAS-04 | Impedir segunda viagem simultânea | RF-RAS-07 | Viagem ativa | Tentar iniciar outra viagem | Tentativa rejeitada ou redirecionada à sessão ativa | S / PROC-05 | A |
| CT-RAS-05 | Encerrar viagem | RF-RAS-05 | Viagem ativa com pendências offline | Encerrar | Captura interrompida; posição ao vivo inativa; pendências preservadas; resumo gerado | S / PROC-05, PROC-06 | C |
| CT-RAS-06 | Manter captura minimizado e com tela bloqueada | RF-RAS-08 | Viagem ativa | Minimizar 10 min; bloquear tela 10 min | Notificação visível; pontos contínuos (intervalo ≈ 5 s) | S / PROC-05 | C |
| CT-RAS-07 | Restaurar sessão ativa | RF-RAS-09 | Viagem ativa | Remover app dos recentes e reabrir; forçar reinício do serviço | Mesmo usuário, viagem e embarcação; sem `tripId` novo | S / PROC-05 | A |
| CT-RAS-08 | Gerar resumo consistente | RF-RAS-06 | 3 pontos a 0, 1000 e 2000 m, velocidades 4/5/6 m/s, 60 min, entregues fora de ordem | Calcular histórico | Duração 60 min; distância ≈ 2000 m (±1 %); média 5 m/s; 3 pontos | U / PROC-01 | A |
| CT-RAS-09 | Exibir posição e trilha no mapa sem bloquear a UI | RF-RAS-04 | Viagem ativa | Observar mapa por 5 min | Marcador e trilha atualizados; sem *jank* perceptível | S / PROC-05 | A |
| CT-RAS-10 | Suavizar velocidade com filtro de Kalman | RF-RAS-03, RF-GEO-05 | — | (a) 60 leituras de 5 m/s; (b) série ruidosa; (c) reset | (a) converge a 5 ± 0,05; (b) variância menor; (c) estado reiniciado | U / PROC-01 | M |
| CT-RAS-11 | Rejeitar ou marcar leituras inválidas | RD-02, RD-04 | Fila vazia | Pontos com lat 95, lat -90,5, lon 181, precisão -1; limites lat ±90, lon ±180 | Inválidos rejeitados ou marcados; limites aceitos | U / PROC-01 | A |
| CT-RAS-12 | Preservar vínculo do ponto com a embarcação | RN-06, RD-01 | — | `copyWith(speed:)`; comparar pontos de embarcações diferentes | `boatId` preservado; pontos distintos não iguais | U / PROC-01 | M |

### 4.5 Offline e sincronização (CT-OFF)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-OFF-01 | Armazenar pontos sem internet | RF-OFF-01 | Rede ausente | Capturar 3 pontos | 3 pendentes locais; nenhum envio | U, S / PROC-01, PROC-06 | C |
| CT-OFF-02 | Recuperar fila após reinício | RF-OFF-01, RNF-CON-04 | 10 pendentes (1 confirmado); um registro corrompido | Encerrar processo/fechar banco e reabrir | 9 pendentes em ordem; corrompido ignorado; limpeza remove só confirmados | U, S / PROC-01, PROC-06 | C |
| CT-OFF-03 | Iniciar sincronização ao reconectar | RF-OFF-03 | 2 pendentes, rede ausente | Restaurar rede | Envio automático; fila vazia | U, S / PROC-01, PROC-06 | C |
| CT-OFF-04 | Falha parcial no lote | RF-OFF-04, RN-08 | 5 pendentes | Servidor recusa o 2º e o 4º | Saem 1, 3, 5; permanecem 2 e 4; próximo ciclo os envia | U / PROC-01 | C |
| CT-OFF-05 | Não duplicar o mesmo ponto | RF-OFF-02, RN-09, RD-07 | — | Inserir o mesmo ponto 3 vezes e sincronizar | 1 pendente; 1 envio lógico | U, R / PROC-01 | C |
| CT-OFF-06 | Alternar Wi-Fi/móvel/offline | RNF-COM-03, RI-07 | Viagem ativa | Wi-Fi → móvel → offline → Wi-Fi | Viagem continua; Wi-Fi→móvel não reenvia; fila íntegra e esvaziada | U, S / PROC-01, PROC-06 | A |
| CT-OFF-07 | Processar em ordem FIFO | RF-OFF-02 | — | Inserir pontos com timestamps fora de ordem | Pendentes retornados/enviados em ordem cronológica | U / PROC-01 | A |
| CT-OFF-08 | Respeitar lote de 50 por ciclo | RF-OFF-05, RNF-DES-06 | Filas de 49, 50 e 51 | Executar 2 ciclos | 1º ciclo ≤ 50; restante no 2º | U / PROC-01 | M |
| CT-OFF-09 | Indicador de pendentes corresponde à fila | RF-OFF-06, RNF-USA-05 | (a) fila do serviço; (b) 3 pendentes no SQLite do rastreamento | Observar o contador exibido pela MapScreen | (a) acompanha inclusões e envio; (b) exibe 3 | U, S / PROC-01, PROC-06 | A |
| CT-OFF-10 | Exceção no envio não bloqueia a fila | RNF-CON-03 | 3 pendentes | Envio do 2º lança exceção | 1º e 3º enviados; 2º pendente e enviado no ciclo seguinte | U / PROC-01 | A |
| CT-OFF-11 | Não perder ponto capturado durante sincronização | RNF-CON-01 | 1 pendente; servidor lento | Salvar novo ponto durante o envio | Novo ponto permanece pendente | U / PROC-01 | C |
| CT-OFF-12 | Teste offline controlado de 60 min | RNF-CON-01, RNF-CON-02 | Dispositivo real em modo avião | Rastrear 60 min offline; reconectar | 100 % dos pontos no Firestore, sem duplicação lógica | S / PROC-06 | C |

### 4.6 Geofencing e alertas (CT-GEO)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-GEO-01 | Classificar posição por distância | RF-GEO-02 | Porto 1 (250/1200 m) | Distâncias 5000, 1201, 1199, 251, 249, 0 m | Fora, fora, aproximando, aproximando, atracado, atracado | U / PROC-01 | M |
| CT-GEO-02 | Cruzar raio de aproximação | RF-GEO-02, RF-GEO-03 | Acompanhamento ativo | Sequência 3000 → 800 m | Estado "aproximando"; uma notificação "Aproximando-se do Porto" | U, S / PROC-01, PROC-07 | A |
| CT-GEO-03 | Cruzar raio de atracação | RF-GEO-03 | Acompanhamento ativo | Sequência 2000 → 100 m em < 3 min | Estado "atracado"; notificação "Atracado no Porto" emitida | U, S / PROC-01, PROC-07 | A |
| CT-GEO-04 | Oscilar junto ao limite | RF-GEO-02, RF-GEO-04 | Acompanhamento ativo | 10 leituras alternando 1195/1205 m | No máximo 1 notificação; estado sem alternância | U / PROC-01 | A |
| CT-GEO-05 | ETA indisponível em baixa velocidade | RN-12, RF-GEO-05 | 1000 m do porto | Velocidades 0; 0,49; 0,50 m/s | Indisponível ("—"), indisponível, ≈ 2000 s | U / PROC-01 | M |
| CT-GEO-06 | ETA dentro da tolerância e bem formatado | RF-GEO-05 | 900 m, 5 m/s | Calcular e formatar | 180 s ± 1 %; "3 min"; 20 s → "< 1 min"; 3720 s → "1h 02min" | U / PROC-01 | A |
| CT-GEO-07 | Catálogo de 13 portos íntegro | RF-GEO-01 | — | Ler catálogo | 13 IDs e nomes únicos; atracação < aproximação; coordenadas na bacia; zonas sem sobreposição | U / PROC-01 | A |
| CT-GEO-08 | Sem acompanhamento não há notificação | RF-GEO-03, RF-PAS-05 | Notificações desativadas | Sequência 2000 → 100 → 2000 m | Nenhuma notificação | U / PROC-01 | M |
| CT-GEO-09 | Notificar saída do porto | RF-GEO-03 | Embarcação atracada; acompanhamento ativo | Sequência 100 → 600 → 1500 m | Notificação "Saiu do Porto"; sem anúncio de aproximação na saída | U, S / PROC-01, PROC-07 | M |
| CT-GEO-10 | Permissão de notificação negada | RI-06 | Android 13+ | Negar POST_NOTIFICATIONS; cruzar raios | App continua sem falha; estados atualizados na tela | S / PROC-07 | M |

### 4.7 Passageiro e mapa (CT-PAS)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-PAS-01 | Listar e selecionar embarcação ativa | RF-PAS-01, RF-PAS-02 | A rastreando; B logado | B abre a lista e seleciona a embarcação de A | Lista só com ativas; mapa abre na embarcação escolhida | S / PROC-08 | A |
| CT-PAS-02 | Receber nova posição dentro do limite | RF-PAS-03, RNF-DES-03 | Conexão estável | 30 posições de A; medir até o marcador de B | Marcador atualizado; p95 ≤ 10 s | S / PROC-08 | A |
| CT-PAS-03 | Sinalizar posição antiga | RF-PAS-03, RN-15 | Última posição de A com > 120 s | B abre o acompanhamento | Posição não apresentada como tempo real (sinalizada ou ocultada com aviso) | S / PROC-08 | A |
| CT-PAS-04 | Apresentar ETA, velocidade, progresso e distância | RF-PAS-04 | Viagem com destino e duração estimada | Velocidade 5 m/s; 30 de 120 min; destino a 9 km; velocidade 0,3 m/s; destino inválido | km/h com 1 casa e ≥ 0; progresso ≈ 25 %; ≈ 9 km e ≈ 30 min; abaixo de 0,5 m/s usa horário planejado; destino inválido ignorado | U, S / PROC-01, PROC-08 | M |
| CT-PAS-05 | Ativar e desativar alertas | RF-PAS-05 | B acompanhando | Desativar alertas e cruzar raio | Sem notificação; estado reiniciado; demais usuários não afetados | U / PROC-01 | B |
| CT-PAS-06 | Nenhuma viagem ativa | UC-03 | Nenhum barqueiro rastreando | B abre a lista | Estado vazio explicativo, sem erro | S / PROC-08 | M |
| CT-PAS-07 | Perda de conexão durante acompanhamento | RNF-CON-05 | B acompanhando | Desligar rede de B por 2 min | Estado degradado com mensagem; recuperação automática | S / PROC-08 | M |
| CT-PAS-08 | Encerrar acompanhamento sem alterar a viagem | UC-03 | B acompanhando | B sai do acompanhamento | Viagem de A inalterada no backend | S, R / PROC-08 | B |

### 4.8 Histórico e chat (CT-HCH)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-HCH-01 | Consultar histórico ordenado | RF-HIS-01 | 2 viagens de A e 1 de outro usuário | Carregar histórico de A | Somente viagens de A, agrupadas por `tripId`, mais recente primeiro | U, S / PROC-01, PROC-04 | M |
| CT-HCH-02 | Visualizar dados da viagem | RF-HIS-02 | Viagem de 2 h, 36 km, 5 m/s | Abrir detalhe | 2 h; 36 km; 18 km/h; rota exibida | U, S / PROC-01, PROC-04 | M |
| CT-HCH-03 | Enviar mensagem | RF-CHAT-01 | A e B logados em dispositivos distintos | B envia "Que horas sai?" | Mensagem persistida uma vez e exibida a ambos | I / PROC-08 | A |
| CT-HCH-04 | Impedir terceiro na conversa | RF-CHAT-03, RNF-SEG-05 | Conversa A–B no emulador | C lê e grava em `chats/A_B/messages` | Negado; participante B lê | R / PROC-02 | C |
| CT-HCH-05 | Gerar ID de conversa determinístico | RF-CHAT-01 | — | `buildChatId(B, A)` e `buildChatId(A, B)` | Mesmo ID, UIDs em ordem | U / PROC-01 | M |
| CT-HCH-06 | Montar lista de conversas | RF-CHAT-02 | Documento de conversa | Desserializar e consultar o outro participante | Participantes, outro nome/ID, última mensagem e instante corretos; fallback "Usuário" | U / PROC-01 | M |
| CT-HCH-07 | Registrar campos obrigatórios da mensagem | RF-CHAT-03 | — | Serializar/desserializar mensagem | id, chatId, senderId, text, timestamp e isRead (falso) presentes | U / PROC-01 | M |
| CT-HCH-08 | Ignorar pontos sem viagem | RF-HIS-01 | Pontos sem `tripId` | Carregar histórico | Lista vazia, sem erro | U / PROC-01 | B |
| CT-HCH-09 | Tolerar metadados ausentes | RF-HIS-02 | Pontos de 1 viagem | (a) metadados falham; (b) metadados presentes | (a) histórico exibido sem rota; (b) partida/chegada/paradas associadas | U / PROC-01 | B |
| CT-HCH-10 | Impedir escrita no histórico de outro usuário | RN-13, RNF-SEG-05 | Pontos de A no emulador | C grava em `locations/A/tracks`; A grava nos próprios | C negado; A permitido | R / PROC-02 | C |

### 4.9 Calendário de viagens (CT-AGE)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-AGE-01 | Agendar viagem válida | RF-AGE-01 | A com embarcação | Embarcação, Itacoatiara → Manaus, parada Silves, saída amanhã, chegada +8 h, 40 assentos | Agenda vinculada a A e exibida na data correta | U, I / PROC-01, PROC-04 | A |
| CT-AGE-02 | Impedir terceiro de cancelar | RF-AGE-03 | Agenda de A no emulador | C atualiza `isCancelled=true` | Negado | R / PROC-02 | C |
| CT-AGE-03 | Classificar futura, passada e cancelada | RF-AGE-04 | Agendas +1 h, -1 h e +1 h cancelada | Classificar | Somente a primeira é futura | U / PROC-01 | M |
| CT-AGE-04 | Cancelar a própria agenda preservando registro | RF-AGE-03 | Agenda de A | A cancela | Atualização permitida; documento mantido com `isCancelled=true` | R, I / PROC-02, PROC-04 | A |
| CT-AGE-05 | Serializar agenda com padrões seguros | RD-01 | — | Round-trip completo; documento só com data | Campos preservados; opcionais nulos/vazios; não cancelada | U / PROC-01 | B |
| CT-AGE-06 | Consulta de futuras exclui canceladas | RF-AGE-02 | 1 futura ativa, 1 futura cancelada, 1 passada | B abre o calendário | Exibe só a futura ativa (ou cancelada claramente sinalizada) | I / PROC-04 | M |
| CT-AGE-07 | Validar formulário de agendamento | RF-AGE-01 | Formulário aberto | Chegada anterior à saída; assentos negativos | Envio bloqueado com mensagem por campo | S / PROC-04 | M |
| CT-AGE-08 | Exibir na data correta (fuso America/Manaus) | RF-AGE-02 | Agenda às 23:30 locais | Abrir calendário | Evento no dia local correto | S / PROC-04 | B |

### 4.10 Segurança (CT-SEG)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-SEG-01 | Impedir leitura/escrita de dados privados de outro usuário | RNF-SEG-02, RNF-SEG-05 | Perfis A e B no emulador | C lê `users/A`; A lê o próprio | C negado; A permitido | R / PROC-02 | C |
| CT-SEG-02 | Impedir acesso não autenticado | RNF-SEG-01 | Dados no emulador | Anônimo lê perfil, grava localização, lê foto | Todas negadas | R / PROC-02 | C |
| CT-SEG-03 | Logs sem token, senha, CPF ou coordenadas | RNF-SEG-03 | Código-fonte; build release | Inspecionar chamadas de log; capturar logcat durante cadastro e viagem | Nenhum dado sensível registrado | E, S / PROC-03, PROC-09 | C |
| CT-SEG-04 | APK sem chave administrativa ou segredo | RNF-SEG-07 | Código e APK | Buscar `private_key`, contas de serviço; descompactar APK | Somente configuração de cliente | E / PROC-03, PROC-09 | C |
| CT-SEG-05 | Usuário inativo não inicia sessão protegida | RN-14 | Conta com `isActive=false` | Login | Acesso negado com mensagem | U, I / PROC-01 | A |
| CT-SEG-06 | Impedir substituição de foto por terceiro | RI-03 | Foto de A no emulador | C envia para `boat_images/boat-a.jpg` | Negado | R / PROC-02 | A |
| CT-SEG-07 | Negar gravação fora dos caminhos permitidos | RI-03 | — | A grava em `outros/arquivo.txt` | Negado | R / PROC-02 | M |
| CT-SEG-08 | Impedir alteração de `userType`/`isActive` alheio | RNF-SEG-02 | Perfil A | C atualiza `users/A` | Negado | R / PROC-02 | C |
| CT-SEG-09 | Rota protegida inacessível após logout | RNF-SEG-01 | Usuário logado | Logout; botão voltar; abrir rota interna | Retorno à autenticação | S / PROC-04 | A |
| CT-SEG-10 | Informar finalidade da localização | RNF-SEG-06 | Instalação limpa | Primeiro uso do rastreamento | Explicação exibida antes do diálogo do sistema | E, S / PROC-05 | A |
| CT-SEG-11 | Release não assinado com chave de depuração | RNF-SEG-07, R-12 | `build.gradle.kts` | Inspecionar `buildTypes.release`; `apksigner verify --print-certs` | Assinatura de produção | E / PROC-03 | A |
| CT-SEG-12 | Transporte somente por TLS | RNF-SEG-04 | Código-fonte | Buscar URLs `http://` | Nenhuma | E / PROC-03 | M |

### 4.11 Interface e acessibilidade (CT-UI)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-UI-01 | Erro identifica o campo e orienta | RNF-USA-03 | Tela de cadastro | Enviar vazio | Mensagem sob cada um dos 6 campos; sem envio | W / PROC-01 | A |
| CT-UI-02 | Estados online/offline, rastreando e pendente distinguíveis | RNF-USA-05 | Viagem ativa | Alternar rede e gerar pendências | Indicadores visuais distintos e corretos | S / PROC-06 | A |
| CT-UI-03 | Rótulos semânticos, alvos e contraste | RNF-USA-04 | Telas de login e cadastro | Diretrizes: alvo ≥ 48 dp, rótulo em tocáveis, contraste ≥ 4,5:1 | Todas atendidas | W / PROC-01 | M |
| CT-UI-04 | Textos e unidades em pt-BR | RI-08 | — | Formatar 1500 m e 3,5 m/s | "1,5 km" e "12,6 km/h" | U / PROC-01 | B |
| CT-UI-05 | Tela compacta com fonte ampliada | RNF-COM-02 | 320 × 568 dp, escala 1,5 | Abrir login e cadastro | Sem *overflow* | W / PROC-01 | M |
| CT-UI-06 | Eficácia das tarefas essenciais | RNF-USA-01 | ≥ 4 participantes | Jornadas da seção 17.2 do PT | ≥ 90 % concluem sem ajuda crítica | A / PROC-12 | A |
| CT-UI-07 | Satisfação (SUS) | RNF-USA-02 | Após CT-UI-06 | Questionário SUS | Média ≥ 68 | A / PROC-12 | M |
| CT-UI-08 | Navegação com TalkBack | RNF-USA-04 | TalkBack ativo | Login, seleção de embarcação, iniciar viagem | Todos os controles anunciados e operáveis | S / PROC-11 | M |

### 4.12 Desempenho, carga e estresse (CT-NF)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-NF-01 | Processamento local do ponto GPS | RNF-DES-02 | Dispositivo de referência (proxy em host) | ≥ 30 amostras de Kalman + gravação SQLite | p95 ≤ 2 s | U, S / PROC-01, PROC-10 | A |
| CT-NF-02 | Atualização para o passageiro | RNF-DES-03 | Conexão estável | 30 amostras (ver CT-PAS-02) | p95 ≤ 10 s | S / PROC-08 | A |
| CT-NF-03 | Sessão contínua de 2 h | RNF-DES-05 | Dispositivo carregado | Rastrear 2 h | Sem ANR, perda ou consumo bloqueador | S / PROC-10 | A |
| CT-NF-04 | Inicialização utilizável | RNF-DES-01 | App instalado, cache aquecido | 30 inicializações a frio | p95 ≤ 5 s | S / PROC-10 | M |
| CT-NF-05 | Início do sync após reconexão | RNF-DES-04 | Pendências | Restaurar rede e medir até o 1º envio | ≤ 30 s | U, S / PROC-01, PROC-06 | A |
| CT-NF-06 | Fila volumosa | RNF-DES-06 | 5.000 pontos | Gravar e consultar lote | Lote = 50, ordem preservada, consulta < 2 s | U / PROC-01 | M |
| CT-NF-07 | Carga do backend | RNF-DES-03 | Emulator Suite | 1, 10, 25 e 50 usuários simulados | Sem erro funcional; tempos dentro do orçamento | R / PROC-10 | B |
| CT-NF-08 | Alternância rápida de conectividade | RNF-CON-02 | 20 pendentes | 100 alternâncias online/offline | Cada ponto enviado exatamente uma vez | U / PROC-01 | A |
| CT-NF-09 | Memória e bateria em 2 h | RNF-DES-05 | DevTools | Medir durante CT-NF-03 | Sem crescimento contínuo de memória; consumo registrado | S / PROC-10 | M |
| CT-NF-10 | Backend indisponível gera estado degradado | RNF-CON-05 | Firestore indisponível | Salvar ponto | Sem exceção ao usuário; ponto guardado localmente | U, S / PROC-01, PROC-06 | A |

### 4.13 Compatibilidade, instalação e web (CT-COM)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-COM-01 | Executar em Android API 30 | RNF-COM-01 | Emulador API 30 | Instalação limpa + smoke (login, mapa, permissões) | Fluxos essenciais sem falha | S / PROC-04 | A |
| CT-COM-02 | Executar em Android API 33 | RNF-COM-01 | Emulador API 33 | Smoke + notificações e mídia | Permissão de notificação solicitada; fluxos ok | S / PROC-04 | A |
| CT-COM-03 | Executar em Android API 34 | RNF-COM-01 | Emulador API 34 | Smoke + serviço em primeiro plano | Serviço do tipo `location` inicia | S / PROC-04 | A |
| CT-COM-04 | Executar em Android API 35 real | RNF-COM-01 | Moto G54 5G | Smoke + GPS em campo | Fluxos ok | S / PROC-04 | A |
| CT-COM-05 | Executar no `minSdk` resolvido | RNF-COM-01 | `minSdk` confirmado (P-02) | Instalação + smoke | Instala e inicia | S / PROC-04 | M |
| CT-COM-06 | Atualizar versão assinada | RNF-COM-04 | Versão anterior instalada | Instalar nova versão com a mesma chave | Atualiza sem perder sessão e fila | S / PROC-04 | M |
| CT-COM-07 | Página web legível em desktop e móvel | RF-DIS-01 | `website/` | Inspecionar viewport; abrir em 1366 px e 360 px | Viewport responsivo; conteúdo legível | E, S / PROC-03, PROC-13 | B |
| CT-COM-08 | Download do APK versionado | RF-DIS-02 | Página publicada | Verificar artefato e clicar em baixar | Arquivo presente, versão exibida igual à do app, HTTP 200 | E, S / PROC-03, PROC-13 | M |

### 4.14 Aceitação (CT-UAT)

| ID | Objetivo | Req. | Pré-condições | Entradas e passos | Resultado esperado | Nível / Proc. | Prior. |
|---|---|---|---|---|---|---|---|
| CT-UAT-01 | Jornada completa do barqueiro | UC-02, RNF-USA-01 | 2 barqueiros convidados | Cadastro → embarcação → rota → iniciar → encerrar → histórico | Conclusão sem ajuda crítica | A / PROC-12 | C |
| CT-UAT-02 | Jornada completa do passageiro | UC-03, RNF-USA-01 | 2 passageiros convidados | Cadastro → lista → acompanhar → indicadores | Conclusão sem ajuda crítica | A / PROC-12 | C |
| CT-UAT-03 | Operar com perda e restauração de conexão | UC-04 | Barqueiro em viagem | Modo avião 10 min e reconectar | Usuário percebe pendências e sincronização | A / PROC-12 | A |
| CT-UAT-04 | Receber alerta de porto | RF-GEO-03 | Rota simulada por GPX | Passageiro acompanha até atracação | Alertas compreendidos | A / PROC-12 | M |
| CT-UAT-05 | Trocar mensagens | RF-CHAT-01 | Pares passageiro–barqueiro | Enviar e responder | Conversa concluída | A / PROC-12 | M |
| CT-UAT-06 | Responder SUS | RNF-USA-02 | Após jornadas | Aplicar questionário | Escores registrados (ver CT-UI-07) | A / PROC-12 | M |

**Totais:** 126 casos — 49 automatizáveis integralmente (U/W/R/E), 33 com parte automatizável e parte em dispositivo, 44 exclusivamente manuais em dispositivo, Firebase de teste ou com usuários.

---

## 5. Procedimentos de teste

Todos os procedimentos começam pela identificação da configuração (seção 14.3 do PT-ATD-001: commit, versão/build, hash do APK, Flutter/Dart, dispositivo, projeto Firebase e versão das regras) e terminam com o registro do resultado e das evidências no mesmo dia.

### PROC-01 — Suíte automatizada em host (unitário e widget)

| Campo | Especificação |
|---|---|
| Objetivo | Executar os casos U e W sem dispositivo e sem Firebase real |
| Casos | Partes U/W de CT-AUT, CT-EMB, CT-RAS, CT-OFF, CT-GEO, CT-PAS, CT-HCH, CT-AGE, CT-SEG-05, CT-UI-01/03/04/05, CT-NF-01/05/06/08/10 |
| Estado inicial | Repositório na configuração registrada; `flutter pub get` concluído |
| Condições de funcionamento | Dependências nativas substituídas: `sqflite_common_ffi` (SQLite do host), canal de `path_provider` → diretório temporário, canal de `connectivity_plus` com estados controlados, espião do canal de notificações; Firebase substituído por dublês em memória |
| Entradas | Massa sintética embutida nos testes (seção 8); cada teste prepara e limpa o próprio estado (`setUp`) |
| Passos | Na raiz do repositório: 1. `flutter test "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/gqs" "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/unit" "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/widget" "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/static" --reporter json > "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/resultados/flutter_test_resultado.json"`; 2. repetir com `--reporter expanded` para log legível (`flutter_test_saida.txt`); 3. consolidar por arquivo e listar falhas com `resultados/resumir.ps1` |
| Avaliação | Cada `test`/`testWidgets` é nomeado com o ID do caso; o caso é aprovado quando todos os seus testes passam; falhas de asserção são defeitos do produto, falhas de carregamento/mocks são bloqueios de ambiente |
| Encerramento | Diretórios temporários descartados pelo sistema; resultados versionados em `Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/resultados/` |

### PROC-02 — Regras Firestore e Storage no Firebase Emulator

| Campo | Especificação |
|---|---|
| Objetivo | Verificar a tabela de decisão de autorização (seção 3.4) |
| Casos | CT-SEG-01, 02, 06, 07, 08; CT-EMB-02, 04, 06; CT-HCH-04, 10; CT-AGE-02, 04 |
| Estado inicial | Emulator Suite (Firestore 8080, Storage 9199), projeto `demo-atd`, regras de `docs/` carregadas pelo teste |
| Condições | Nunca usar projeto de produção; JDK compatível com o `firebase-tools` |
| Entradas | Antes de cada teste: limpeza dos emuladores e criação, sem regras, de perfis A/B, embarcação, ponto, conversa, agenda e foto |
| Passos | `cd "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/firebase_rules" && npm install && npm test` (regras vigentes de `docs/`); para verificar a correção: `RULES=proposta npm test` |
| Avaliação | `assertFails` para operações que devem ser negadas e `assertSucceeds` para as permitidas; relatório JUnit em `resultado-regras.xml` |
| Encerramento | Emuladores encerrados pelo `emulators:exec` |

### PROC-03 — Análise estática e inspeção de configuração

| Campo | Especificação |
|---|---|
| Objetivo | Verificar RNF-MAN-01 e os controles verificáveis no código (logs, segredos, assinatura, TLS, web) |
| Casos | CT-SEG-03, 04, 11, 12; CT-COM-07, 08 (partes E); RNF-MAN-01 |
| Passos | 1. `flutter analyze "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite" > "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/resultados/flutter_analyze.txt"` (no Windows, executar a partir de um caminho sem acentos, p. ex. `subst T: <repositório>`, porque o servidor de análise do Dart 3.13 trunca caminhos não ASCII); 2. `flutter test "Teste Verificação e validação/Trabalho3_Implementacao_Execucao_Relatorio/suite/static"` |
| Avaliação | RNF-MAN-01 aprovado se não houver item de severidade *error*; avisos são registrados como observações; inspeções automatizadas falham ao encontrar o padrão proibido e listam arquivo:linha |

### PROC-04 — Instalação, smoke e fluxos de integração em dispositivo

| Campo | Especificação |
|---|---|
| Objetivo | Executar casos I/S de autenticação, cadastro, calendário e compatibilidade |
| Casos | CT-AUT-01..07, 11, 12; CT-EMB-01, 03..06, 08, 09; CT-HCH-01, 02; CT-AGE-01, 04, 06..08; CT-SEG-09; CT-COM-01..06 |
| Estado inicial | APK candidato instalado (instalação limpa); projeto Firebase de teste; contas A, B e C; data/hora automáticas, fuso America/Manaus |
| Passos | 1. Smoke: abrir app, login, mapa, logout; 2. executar cada caso na ordem da seção 16.1 do PT; 3. conferir no console Firebase de teste o documento resultante; 4. repetir o smoke na matriz de APIs |
| Avaliação | Comparar tela e documento persistido com o resultado esperado; captura de tela por passo crítico |

### PROC-05 — Rastreamento em dispositivo

| Campo | Especificação |
|---|---|
| Casos | CT-RAS-01, 02, 04..07, 09; CT-EMB-05; CT-SEG-10 |
| Estado inicial | Moto G54 5G (API 35), bateria > 60 %, otimização de bateria padrão, GPS ligado, conta A com embarcação e rota |
| Passos | 1. Iniciar viagem concedendo permissões; 2. tentar segunda viagem; 3. minimizar 10 min e bloquear tela 10 min; 4. remover dos recentes e reabrir; 5. `adb shell am kill` e reabrir; 6. revogar localização nas configurações; 7. encerrar; 8. exportar o SQLite (`adb exec-out run-as … cat databases/…`) e os documentos do Firestore |
| Avaliação | Intervalo entre timestamps consecutivos ≈ 5 s, sem lacunas > 30 s; mesmo `tripId` após restauração; notificação persistente presente durante a viagem |

### PROC-06 — Offline controlado e reconexão

| Campo | Especificação |
|---|---|
| Casos | CT-OFF-01..03, 06, 09 (parte S), 12; CT-RAS-05; CT-NF-05, 10; CT-UI-02 |
| Estado inicial | Viagem ativa; contagem inicial de pontos local e remota registrada |
| Passos | 1. Modo avião por 60 min com rastreamento; 2. registrar contador de pendentes exibido e `SELECT COUNT(*) … WHERE synced=0`; 3. encerrar o processo e reabrir; 4. restaurar Wi-Fi e cronometrar até o 1º documento novo no Firestore; 5. alternar Wi-Fi → móvel → offline → Wi-Fi; 6. encerrar a viagem ainda offline, reconectar e aguardar 10 min (RB-03) |
| Avaliação | Perda = pontos não recuperados ÷ pontos aceitos = 0 %; duplicidade lógica = 0 %; contador exibido = contagem SQLite; início do sync ≤ 30 s |

### PROC-07 — Geofencing com rota simulada

| Campo | Especificação |
|---|---|
| Casos | Partes S de CT-GEO-02, 03, 09; CT-GEO-10; CT-UAT-04 |
| Estado inicial | Dispositivo com app de localização simulada (opção do desenvolvedor) e arquivo GPX de aproximação ao Pier Urbano de Itacoatiara (−3,148781; −58,449257) de 3 km até 100 m a 3 m/s e retorno a 2 km |
| Passos | 1. Passageiro B acompanha a embarcação; 2. reproduzir o GPX; 3. registrar horário e texto de cada notificação; 4. repetir com permissão de notificação negada |
| Avaliação | Sequência esperada: aproximação → atracação → saída, uma de cada; com permissão negada, nenhum *crash* |

### PROC-08 — Acompanhamento pelo passageiro e latência

| Campo | Especificação |
|---|---|
| Casos | CT-PAS-01..03, 06..08; CT-HCH-03; CT-NF-02 |
| Estado inicial | Dois dispositivos com relógio sincronizado por NTP: A barqueiro rastreando, B passageiro |
| Passos | 1. B lista e seleciona a embarcação; 2. durante 30 pontos, registrar o timestamp do ponto e o instante em que o marcador de B muda (gravação de tela a 60 fps); 3. interromper o rastreamento de A por 3 min; 4. desligar a rede de B; 5. trocar mensagens |
| Avaliação | p95 da latência ≤ 10 s; posição antiga sinalizada; mensagens uma vez em cada lado |

### PROC-09 — Segurança em dispositivo e APK

| Casos | Partes S de CT-SEG-03 e CT-SEG-04 |
|---|---|
| Passos | 1. `adb logcat -c`; executar cadastro, login e uma viagem com o build release; `adb logcat -d > logcat.txt`; procurar CPF, e-mail, coordenadas, tokens; 2. `apktool d app-release.apk` e procurar `private_key`, `service_account`, chaves de servidor |
| Avaliação | Nenhuma ocorrência; evidências sanitizadas antes do arquivamento |

### PROC-10 — Desempenho, estabilidade e carga

| Casos | CT-NF-01 (dispositivo), 03, 04, 07, 09 |
|---|---|
| Passos | 1. Flutter DevTools em modo *profile*; 2. 30 inicializações a frio (`adb shell am start -W`); 3. sessão de 2 h com registro de memória a cada 10 min, temperatura e bateria; 4. carga no emulador com 1/10/25/50 clientes simultâneos gravando pontos |
| Avaliação | p95 dentro dos limites; ausência de ANR; crescimento de memória < 10 % após a 1ª hora |

### PROC-11 — Acessibilidade manual

| Casos | CT-UI-08 e revisão de CT-UI-03 em todas as telas |
|---|---|
| Passos | Accessibility Scanner em cada tela; TalkBack nas jornadas de login, seleção de embarcação e início de viagem |
| Avaliação | Nenhum bloqueio crítico; achados classificados por severidade |

### PROC-12 — Aceitação com usuários e SUS

| Casos | CT-UAT-01..06, CT-UI-06, CT-UI-07 |
|---|---|
| Passos | 1. Termo de consentimento; 2. execução das jornadas sem treinamento e sem indução; 3. observador registra conclusão, tempo e pedidos de ajuda; 4. SUS ao final |
| Avaliação | ≥ 90 % de conclusão sem ajuda crítica; SUS médio ≥ 68 |

### PROC-13 — Página web e download

| Casos | Partes S de CT-COM-07 e CT-COM-08 |
|---|---|
| Passos | Abrir a página publicada em 1366 px e 360 px; clicar em "Baixar APK"; registrar código HTTP, tamanho e hash SHA-256 do arquivo e comparar com o APK candidato |
| Avaliação | HTTP 200; hash igual ao do APK aprovado; versão exibida = `pubspec.yaml` |

---

## 6. Avaliação da testabilidade dos requisitos

### 6.1 Critérios

Um requisito foi considerado testável quando: (1) é **inequívoco**; (2) possui **oráculo** — resultado esperado verificável; (3) define as **condições** de entrada/ambiente; (4) o resultado é **observável** pelo testador; e (5) é **mensurável** quando trata de desempenho ou qualidade.

### 6.2 Resultado geral

| Grupo | Total | Testável como escrito | Testável com ressalva | Não testável sem revisão |
|---|---:|---:|---:|---:|
| RF | 51 | 36 | 14 | 1 |
| RNF | 31 | 22 | 8 | 1 |
| RN | 15 | 11 | 4 | 0 |
| RD | 7 | 5 | 1 | 1 |
| RI | 8 | 6 | 2 | 0 |
| **Total** | **112** | **80 (71 %)** | **29 (26 %)** | **3 (3 %)** |

Além dos requisitos, a pós-condição do caso de uso UC-01 também foi classificada como não testável (AT-03).

### 6.3 Requisitos com ressalva ou não testáveis

| ID | Requisito | Testabilidade | Problema | Redação ou definição proposta |
|---|---|---|---|---|
| AT-01 | RF-RAS-03 | Ressalva | "Periodicamente" não define o intervalo (o código usa 5 s). | "…coletar um ponto a cada 5 s (±1 s) com a viagem ativa." |
| AT-02 | RF-RAS-07 | Ressalva | "Rejeitada **ou** redirecionada" admite dois oráculos. | Escolher um comportamento: "redirecionar à sessão ativa com aviso". |
| AT-03 | UC-01 (pós-condição) | Não testável | "Operação revertida/recuperável" não define qual das duas. | "Se o perfil não for persistido após 3 tentativas, a credencial criada deve ser excluída e a mensagem 'Não foi possível concluir o cadastro' exibida." |
| AT-04 | RF-GEO-02 | Ressalva | "Sem alternância indevida" não quantifica histerese. | "Mudança de zona só é aceita após 2 leituras consecutivas ou 20 m além do raio." |
| AT-05 | RF-GEO-04 | Ressalva | Intervalo de *debounce* não consta do requisito (código: 3 min) e não diz se é por porto ou por tipo de evento. | "Intervalo mínimo de 3 min entre notificações **do mesmo tipo** para o mesmo porto." |
| AT-06 | RF-GEO-05 | Ressalva | Tolerância do ETA não definida (CT-GEO-06 usa 1 %). | "ETA = distância ÷ velocidade suavizada, arredondado ao minuto; erro de cálculo ≤ 1 %." |
| AT-07 | RF-PAS-03 / RN-15 | Ressalva | "Dados antigos" sem limiar; o código oculta posições > 120 s em vez de sinalizá-las. | "Posições com mais de 120 s devem ser exibidas com o rótulo 'Atualizada há N min'." |
| AT-08 | RF-PAS-01 | Ressalva | "Estado compatível" não definido. | "Exibir embarcações com posição ao vivo `active=true` atualizada nos últimos 120 s." |
| AT-09 | RF-PAS-04 | Ressalva | Fórmula de "progresso" não definida (código: tempo decorrido ÷ duração estimada). | Definir progresso por tempo ou por distância. |
| AT-10 | RF-HIS-01 | Ressalva | "Ordem cronológica" não define sentido (código: mais recente primeiro). | "…em ordem cronológica decrescente." |
| AT-11 | RF-OFF-06 | Ressalva | Não define qual fila é a fonte de verdade (SQLite × SharedPreferences, RB-02). | "O indicador deve exibir a quantidade de pontos com `synced=0` no SQLite." |
| AT-12 | RF-AGE-04 | Ressalva | Fronteira passada/futura (saída ou chegada estimada?) e fuso não definidos. | "Futura: saída > agora (America/Manaus) e não cancelada." |
| AT-13 | RF-AUT-05 | Ressalva | Perfil atribuído no primeiro login Google não definido (código: passageiro). | Especificar a escolha de perfil no primeiro acesso. |
| AT-14 | RF-DIS-01 | Ressalva | "Legível" é subjetivo. | "Sem rolagem horizontal em 360 px; fonte ≥ 16 px." |
| AT-15 | RF-ROT-01 | Ressalva | "Rotas disponíveis" — próprias ou de todos? | Definir escopo de visibilidade. |
| AT-16 | RF-CHAT-01 | Não testável | "Conversa autorizada" não define quem pode iniciar conversa com quem. | "Passageiro pode iniciar conversa com o proprietário de qualquer embarcação ativa." |
| AT-17 | RNF-DES-01 | Ressalva | Dispositivo de referência não definido no DR (definido no PT). | Referenciar o Moto G54 5G (API 35). |
| AT-18 | RNF-DES-05 | Ressalva | "Fluida" sem métrica. | "Sem ANR e com ≥ 95 % dos quadros abaixo de 16 ms." |
| AT-19 | RNF-USA-04 | Ressalva | "Quando aplicável" abre exceções não listadas. | Remover a ressalva ou listar exceções (mapa). |
| AT-20 | RNF-USA-01 | Ressalva | "Ajuda crítica" não definida. | "Ajuda crítica = intervenção do observador sem a qual a tarefa não seria concluída." |
| AT-21 | RNF-COM-02 | Ressalva | Conjunto de dispositivos remetido ao PT, que só define "tela compacta e ampla". | Fixar resoluções (320, 360, 412 dp) e escalas de fonte (1,0; 1,3; 1,5). |
| AT-22 | RNF-SEG-06 | Ressalva | Forma e momento do aviso de finalidade não definidos. | "Tela explicativa antes do diálogo de permissão do sistema." |
| AT-23 | RNF-SEG-02 | Não testável hoje | Regras de produção não existem; só há regras de desenvolvimento. | Entregar regras de produção versionadas (proposta verificada em RRT-ATD-001, Apêndice B). |
| AT-24 | RNF-CON-05 | Ressalva | "Mensagem compreensível" é subjetivo. | Listar mensagens por falha (GPS, rede, Firebase, mapa). |
| AT-25 | RNF-MAN-02 | Ressalva | Não fixa cobertura mínima. | "Cobertura de linhas ≥ 80 % nos módulos listados." |
| AT-26 | RN-03 | Ressalva | "Políticas mais fortes podem ser exigidas" — requisito condicional. | Definir a política de produção. |
| AT-27 | RN-13 | Ressalva | "Finalidade e menor privilégio" sem regras concretas. | Usar a tabela de decisão da seção 3.4 como especificação. |
| AT-28 | RN-14 | Ressalva | Quem inativa e quais operações são "protegidas" não definidos. | "Conta com `isActive=false` não autentica." |
| AT-29 | RD-04 | Ressalva | "Rejeitadas **ou** marcadas" e "precisão inválida" sem limiar. | "Rejeitar coordenadas fora dos limites e marcar `lowAccuracy` acima de 50 m." |
| AT-30 | RD-05 | Não testável | Política de retenção/anonimização não definida (P-03). | Definir prazo de retenção e procedimento de exclusão. |
| AT-31 | RI-05 | Ressalva | "Política de uso" do OSM não detalhada. | Exigir atribuição visível e *User-Agent* identificado. |
| AT-32 | RI-07 | Ressalva | Não define tempo para atualizar o estado. | "Estado de sincronização atualizado em ≤ 5 s após a mudança de rede." |

### 6.4 Conclusão da avaliação

Os requisitos de maior risco (autorização, persistência offline e rastreamento em segundo plano) estão escritos de forma testável, mas três requisitos (RF-CHAT-01, RNF-SEG-02 e RD-05) e a pós-condição do UC-01 não possuem oráculo e precisam de decisão do responsável pelo produto antes da execução formal (AT-03, AT-16, AT-23, AT-30), assim como o desempate entre "ocultar" e "sinalizar" posições antigas (AT-07). Até a revisão, os casos correspondentes adotam o resultado esperado proposto na coluna da direita, registrado como premissa.

---

## 7. Matriz de rastreabilidade

### 7.1 Requisitos funcionais

| Requisito | Casos de teste | Procedimentos |
|---|---|---|
| RF-AUT-01 | CT-AUT-01, CT-AUT-02 | PROC-01, PROC-04 |
| RF-AUT-02 | CT-AUT-01, CT-AUT-02 | PROC-01, PROC-04 |
| RF-AUT-03 | CT-AUT-03, CT-AUT-08, CT-AUT-10, CT-UI-01 | PROC-01 |
| RF-AUT-04 | CT-AUT-04, CT-AUT-05 | PROC-01, PROC-04 |
| RF-AUT-05 | CT-AUT-11 | PROC-04 |
| RF-AUT-06 | CT-AUT-07 | PROC-01, PROC-04 |
| RF-AUT-07 | CT-AUT-06, CT-SEG-09 | PROC-01, PROC-04 |
| RF-PER-01 | CT-AUT-12 | PROC-04 |
| RF-EMB-01 | CT-EMB-01, CT-EMB-07 | PROC-01, PROC-04 |
| RF-EMB-02 | CT-EMB-03, CT-EMB-09 | PROC-04 |
| RF-EMB-03 | CT-EMB-02, CT-EMB-04 | PROC-02, PROC-04 |
| RF-EMB-04 | CT-EMB-06 | PROC-02, PROC-04 |
| RF-ROT-01 | CT-EMB-08 | PROC-01, PROC-04 |
| RF-ROT-02 | CT-EMB-05 | PROC-05 |
| RF-ROT-03 | CT-EMB-05 | PROC-05 |
| RF-RAS-01 | CT-RAS-01, CT-RAS-02 | PROC-05 |
| RF-RAS-02 | CT-RAS-01 | PROC-05 |
| RF-RAS-03 | CT-RAS-03, CT-RAS-10, CT-RAS-12 | PROC-01, PROC-05 |
| RF-RAS-04 | CT-RAS-09 | PROC-05 |
| RF-RAS-05 | CT-RAS-05 | PROC-05, PROC-06 |
| RF-RAS-06 | CT-RAS-08 | PROC-01 |
| RF-RAS-07 | CT-RAS-04 | PROC-05 |
| RF-RAS-08 | CT-RAS-06 | PROC-05 |
| RF-RAS-09 | CT-RAS-07 | PROC-05 |
| RF-OFF-01 | CT-OFF-01, CT-OFF-02 | PROC-01, PROC-06 |
| RF-OFF-02 | CT-OFF-05, CT-OFF-07 | PROC-01 |
| RF-OFF-03 | CT-OFF-03, CT-UAT-03 | PROC-01, PROC-06, PROC-12 |
| RF-OFF-04 | CT-OFF-04 | PROC-01 |
| RF-OFF-05 | CT-OFF-08 | PROC-01 |
| RF-OFF-06 | CT-OFF-09 | PROC-01, PROC-06 |
| RF-GEO-01 | CT-GEO-07 | PROC-01 |
| RF-GEO-02 | CT-GEO-01, CT-GEO-02, CT-GEO-04 | PROC-01, PROC-07 |
| RF-GEO-03 | CT-GEO-02, CT-GEO-03, CT-GEO-08, CT-GEO-09, CT-UAT-04 | PROC-01, PROC-07, PROC-12 |
| RF-GEO-04 | CT-GEO-04 | PROC-01 |
| RF-GEO-05 | CT-GEO-05, CT-GEO-06 | PROC-01 |
| RF-PAS-01 | CT-PAS-01, CT-PAS-06 | PROC-08 |
| RF-PAS-02 | CT-PAS-01, CT-PAS-08 | PROC-08 |
| RF-PAS-03 | CT-PAS-02, CT-PAS-03 | PROC-08 |
| RF-PAS-04 | CT-PAS-04 | PROC-01, PROC-08 |
| RF-PAS-05 | CT-PAS-05, CT-GEO-08 | PROC-01 |
| RF-HIS-01 | CT-HCH-01, CT-HCH-08 | PROC-01, PROC-04 |
| RF-HIS-02 | CT-HCH-02, CT-HCH-09 | PROC-01, PROC-04 |
| RF-CHAT-01 | CT-HCH-03, CT-HCH-05, CT-UAT-05 | PROC-01, PROC-08, PROC-12 |
| RF-CHAT-02 | CT-HCH-06 | PROC-01 |
| RF-CHAT-03 | CT-HCH-04, CT-HCH-07 | PROC-01, PROC-02 |
| RF-AGE-01 | CT-AGE-01, CT-AGE-07 | PROC-01, PROC-04 |
| RF-AGE-02 | CT-AGE-06, CT-AGE-08 | PROC-04 |
| RF-AGE-03 | CT-AGE-02, CT-AGE-04 | PROC-02, PROC-04 |
| RF-AGE-04 | CT-AGE-03 | PROC-01 |
| RF-DIS-01 | CT-COM-07 | PROC-03, PROC-13 |
| RF-DIS-02 | CT-COM-08 | PROC-03, PROC-13 |

### 7.2 Requisitos não funcionais, regras, dados e interfaces

| Requisito | Casos de teste |
|---|---|
| RNF-SEG-01 | CT-SEG-02, CT-SEG-09 |
| RNF-SEG-02 | CT-SEG-01, CT-SEG-08 |
| RNF-SEG-03 | CT-SEG-03 |
| RNF-SEG-04 | CT-SEG-12 |
| RNF-SEG-05 | CT-SEG-01, CT-HCH-04, CT-HCH-10 |
| RNF-SEG-06 | CT-SEG-10 |
| RNF-SEG-07 | CT-SEG-04, CT-SEG-11 |
| RNF-DES-01 | CT-NF-04 |
| RNF-DES-02 | CT-NF-01 |
| RNF-DES-03 | CT-NF-02, CT-PAS-02, CT-NF-07 |
| RNF-DES-04 | CT-NF-05 |
| RNF-DES-05 | CT-NF-03, CT-NF-09 |
| RNF-DES-06 | CT-OFF-08, CT-NF-06 |
| RNF-CON-01 | CT-OFF-11, CT-OFF-12 |
| RNF-CON-02 | CT-OFF-12, CT-NF-08 |
| RNF-CON-03 | CT-OFF-10 |
| RNF-CON-04 | CT-OFF-02 |
| RNF-CON-05 | CT-NF-10, CT-PAS-07 |
| RNF-USA-01 | CT-UI-06, CT-UAT-01, CT-UAT-02 |
| RNF-USA-02 | CT-UI-07, CT-UAT-06 |
| RNF-USA-03 | CT-UI-01, CT-AUT-05 |
| RNF-USA-04 | CT-UI-03, CT-UI-08 |
| RNF-USA-05 | CT-UI-02, CT-OFF-09 |
| RNF-COM-01 | CT-COM-01 a CT-COM-05 |
| RNF-COM-02 | CT-UI-05 |
| RNF-COM-03 | CT-OFF-06 |
| RNF-COM-04 | CT-COM-06 |
| RNF-MAN-01 | PROC-03 (análise estática) |
| RNF-MAN-02 | PROC-01 (existência e aprovação da suíte) |
| RNF-MAN-03 | Este documento (IDs rastreáveis) |
| RNF-MAN-04 | CT-SEG-04 |
| RN-01 | CT-AUT-01 |
| RN-02 | CT-AUT-03 |
| RN-03 | CT-AUT-08 |
| RN-04 | CT-AUT-09 |
| RN-05 | CT-EMB-02 |
| RN-06 | CT-EMB-05, CT-RAS-12 |
| RN-07 | CT-RAS-03, CT-OFF-07 |
| RN-08 | CT-OFF-04, CT-OFF-02 |
| RN-09 | CT-OFF-05 |
| RN-10 | CT-RAS-03, CT-PAS-04 |
| RN-11 | CT-HCH-02, CT-RAS-08 |
| RN-12 | CT-GEO-05, CT-PAS-04 |
| RN-13 | CT-SEG-01, CT-HCH-10 |
| RN-14 | CT-SEG-05 |
| RN-15 | CT-PAS-03 |
| RD-01 | CT-EMB-10, CT-RAS-12, CT-AGE-05 |
| RD-02 | CT-RAS-11 |
| RD-03 | CT-RAS-03, CT-OFF-07 |
| RD-04 | CT-RAS-11 |
| RD-05 | Bloqueado até definição da política (AT-30) |
| RD-06 | CT-SEG-03, CT-SEG-04 |
| RD-07 | CT-OFF-05, CT-NF-08 |
| RI-01 | CT-AUT-05 |
| RI-02 | CT-SEG-01, CT-SEG-02 |
| RI-03 | CT-EMB-06, CT-SEG-06, CT-SEG-07 |
| RI-04 | CT-RAS-02 |
| RI-05 | CT-PAS-07 (falha de blocos), PROC-13 (atribuição) |
| RI-06 | CT-GEO-10 |
| RI-07 | CT-OFF-06 |
| RI-08 | CT-UI-04 |

Cobertura: todos os 112 requisitos possuem ao menos um caso ou procedimento associado; RD-05 permanece bloqueado por depender de política inexistente.

---

## 8. Dados de teste

| Dado | Valores | Observação |
|---|---|---|
| CPFs válidos sintéticos | 529.982.247-25; 111.444.777-35 | Dígitos verificadores corretos; não associados a pessoas reais |
| CPFs inválidos | 123.456.789-00; 529.982.247-15; 529.982.247-26; 000.000.000-00 | Partições da seção 3.2 |
| E-mails | `*@teste.example` | Domínio reservado (RFC 2606) |
| Contas | A `uid-barqueiro-a`; B `uid-passageiro-b`; C `uid-atacante-c`; conta inativa | Emulador e projeto de teste |
| Porto de referência | Pier Urbano de Itacoatiara (−3,148781; −58,449257), raios 250/1200 m | Posições geradas por deslocamento em latitude (1° ≈ 111.319,49 m) |
| Rota GPX | 3 km → 100 m → 2 km do porto 1, 3 m/s | PROC-07 |
| Filas | 0, 1, 49, 50, 51, 500, 5.000 pontos | Valor-limite do lote |
| Instante base | 1757239200000 ms (07/09/2026 10:00 UTC) | Timestamps determinísticos |

Ao final, a massa do projeto de teste deve ser removida; nos emuladores ela é descartada a cada teste.

---

## 9. Conclusão

A análise transformou os objetivos do PT-ATD-001 em 39 condições de teste, 126 casos de teste especificados e 13 procedimentos de execução. A revisão da base produziu 18 achados (RB-01 a RB-18), dos quais 15 apontam defeitos prováveis no código ou na configuração — convertidos em casos de teste específicos — e 3 tratam de inconsistências documentais. A avaliação de testabilidade classificou 71 % dos requisitos como testáveis como escritos, 26 % como testáveis com ressalva e identificou três requisitos e uma pós-condição de caso de uso que dependem de decisão do responsável pelo produto.

Os casos marcados como U, W, R e E podem ser implementados e executados imediatamente, sem dispositivo; os casos I, S e A dependem do projeto Firebase de teste (PP-03), do dispositivo de referência e dos participantes de aceitação. A implementação, a execução e os resultados estão no Relatório de Resumo de Testes RRT-ATD-001, na pasta `Trabalho3_Implementacao_Execucao_Relatorio`.
