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
