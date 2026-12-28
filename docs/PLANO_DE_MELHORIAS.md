# Plano de melhorias — AmazonTrackData

**Data:** 27/12/2026
**Base:** branch `fix/aceite-v1.1` (commit `9e128e4`) com as alterações locais ainda não commitadas
**Como foi feito:** três auditorias de leitura (código de `lib/`; segurança, Firebase e build Android; testes, CI e repositório), seguidas de conferência direta dos achados mais graves no código. Os itens marcados com ✔ foram conferidos linha a linha; os demais vêm da leitura das auditorias e devem ser confirmados ao implementar. Nenhum defeito foi reproduzido em aparelho.

**Esforço:** P = até meio dia · M = 1 a 3 dias · G = uma semana ou mais.
**[DECISÃO]** = depende de uma escolha sua antes de começar.

---

## 1. Resumo

1. **O que está pronto para distribuir não é a versão corrigida.** `main`, `release`, a tag v1.0.0 e o APK do site (11/08, assinado com a chave de depuração) ainda são anteriores às correções da v1.1. As correções estão em `fix/aceite-v1.1` e no PR #1 para `develop`.
2. **As regras do Firebase ainda expõem localização.** Mesmo as regras novas de `docs/` (ainda não publicadas) permitem que qualquer usuário autenticado leia o histórico de GPS e a posição ao vivo de qualquer outro usuário, e descubra o uid de alguém a partir do CPF. ✔
3. **O núcleo do produto, rastreamento e sincronização offline, tem defeitos prováveis graves.** Sem internet o rastreamento pode nem iniciar (✔ `await` na gravação dos metadados da viagem), o serviço pode não encerrar, e há duas filas offline, uma delas sem uso.
4. **A troca de conta não é segura.** O logout não para o rastreamento em segundo plano (✔), e os providers de login e logout ficam em cache (✔), de modo que a segunda conta na mesma sessão pode ver dados da anterior.
5. **Os testes passam, mas cobrem pouco do que importa.** São 234 testes aprovados com 43 % de linhas apenas nos arquivos carregados. O datasource do Firestore, o serviço de rastreamento e os providers de localização têm 0 %. O build de release do CI vai falhar ao chegar em `release`/`main` (✔).

---

## 2. Decisões que dependem de você

| # | Decisão | Por que importa |
| --- | --- | --- |
| D1 | Quem pode ver o trajeto de quem: só o dono, passageiros vinculados a uma viagem, ou qualquer usuário (só a posição ao vivo de barqueiros ativos)? | Define as regras de `tracks`, `tripMeta` e `livePositions` (Fase 1). |
| D2 | Trocar o `applicationId` (`com.example.amazontrackdata`) antes da próxima distribuição? | Exige registrar um novo app no Firebase e novo `google-services.json`; feito junto com a troca da chave, o usuário reinstala uma vez só. |
| D3 | As exclusões de `macos/`, `windows/`, `linux/` e `web/` são intencionais (app só Android/iOS)? | Há 65 exclusões pendentes na cópia local. |
| D4 | Barqueiro é autodeclarado ou precisa de aprovação? | Hoje qualquer cadastro escolhe `userType: barqueiro`. |
| D5 | Política de privacidade, retenção dos trajetos (ex.: 90 dias) e exclusão de conta. | LGPD: o app coleta CPF e localização contínua. |
| D6 | Distribuição: continuar com APK no site ou passar para GitHub Releases (e futuramente Play Store)? | O APK de 60 MB está versionado no git. |
| D7 | Publicar as regras e o índice de CPFs em produção, e quando. | Ação em produção; só com sua autorização. |

---

## 3. Plano por fases

### Fase 0 — Arrumar a casa (1 a 2 dias)

**Situação em 27/12/2026:** feita na branch `chore/fase-0` (commits locais, sem push), exceto a proteção de branches no GitHub (adiada por decisão do dono) e o resto da pasta `linux/` (seis arquivos sem `runner/`, que voltou a constar nas exclusões do analisador; decidir se sai). D3 decidida: o app é só Android e iOS.

| Item | Onde | Esforço |
| --- | --- | --- |
| Decidir D3 e commitar as exclusões de plataformas e da pasta antiga `testes/` em commits separados; limpar web/macos de `lib/firebase_options.dart`. | cópia local | P |
| Commitar o `google-services.json` atualizado (acrescenta os clientes OAuth do Google Sign-In). | `android/app/` | P |
| Incluir `android/build/` no `.gitignore`. | `.gitignore` | P |
| Remover os três pontos de entrada quebrados (`app_test`, `barqueiro_test`, `passageiro_test` importam `../testes/...`, que não existe). | `integration_test/` | P |
| Antes de versionar `reteste_v3_test.dart`, trocar a senha fixa por `--dart-define`. | `integration_test/reteste_v3_test.dart:53` | P |
| Remover dependências sem uso: `dio`, `get_it`, `riverpod_annotation`, `riverpod_generator`, `build_runner` (✔ sem imports); decidir entre usar ou remover `cached_network_image`. | `pubspec.yaml` | P |
| Remover `assets/images/` e `assets/icons/` do `pubspec.yaml` (pastas inexistentes geram aviso). | `pubspec.yaml:86-87` | P |
| Reescrever o `README.md` (hoje é o texto padrão do Flutter): propósito, versão do Flutter, Firebase, `key.properties`, como rodar app e testes, branches. | `README.md` | P |
| Proteger `main` e `release` no GitHub (exigir PR e os checks `app` e `website`). | GitHub | P |
| Remover o worktree temporário da `documentacao` depois de commitar a v3.1 do relatório. | git | P |

### Fase 1 — Segurança e privacidade (bloqueia a próxima distribuição)

**Situação em 27/12/2026:** D1 decidida (opção a: cada usuário vê só o próprio histórico; posição ao vivo, pontos e metadados da viagem em andamento visíveis a autenticados só para barqueiros em viagem). Regras corrigidas em `docs/` na branch `fix/regras-firebase`, **ainda não publicadas**: localização conforme D1, índice de CPF sem descoberta do dono e com uma reserva por perfil, `tripSummaries` só do dono, conversas com participantes fixos pelo `chatId` e mensagens imutáveis, Storage sem SVG. O app passou a filtrar `userType == 'barqueiro'` nas posições ao vivo, a ler só os metadados da viagem ativa no ETA e a tratar acesso negado no índice como CPF em uso. `rules.test.mjs`: 55 testes (28 novos; 14 reprovavam nas regras anteriores). Posição ativa só com embarcação do próprio usuário (impede falsificar um barco no mapa; 1 leitura extra por atualização). Faltam a validação de tipos e tamanhos, `isActive` nas demais coleções, App Check, LGPD e a publicação (D7).

**Ordem de publicação:** distribuir primeiro o app com estes ajustes e só depois publicar as regras. Com as regras novas, versões antigas do app ficam com o mapa vazio (consulta de posições sem o filtro de barqueiro), não carregam o card da viagem ativa e, no cadastro com CPF já usado, mostram erro genérico e deixam uma conta órfã no Auth.

Riscos residuais das regras: (a) uma posição que ficou `active: true` (app encerrado sem parar a viagem) mantém pública a viagem até a próxima atualização; o corte de 60 s é só no cliente; (b) num chat, o participante ainda pode sobrescrever por merge o nome exibido do outro e a última mensagem, sem efeito de acesso; (c) pontos de uma viagem encerrada que sincronizam atrasados geram acesso negado no listener de quem acompanhava, sem efeito visível.

| Item | Onde | Esforço |
| --- | --- | --- |
| **Regras de localização** conforme D1: histórico (`tracks`, `tripMeta`) só para o dono ou vínculo; `livePositions` só de barqueiro ativo e sem nome de passageiro. ✔ hoje `allow read: if signedIn()` | `docs/FIRESTORE_RULES.txt:80-90` | G |
| **Índice de CPF:** `get` só para o próprio dono (`resource.data.uid == request.auth.uid`); a unicidade passa a ser verificada no servidor (Cloud Function) ou por `create` falhando quando o documento já existe. Impedir reservar vários CPFs. ✔ | `docs/FIRESTORE_RULES.txt:50-57` | M |
| `tripSummaries`: separar `create`/`update` e exigir `resource.data.userId == auth.uid` no update. ✔ | `docs/FIRESTORE_RULES.txt:118-122` | P |
| Chats: validar `participants` contra o `chatId`; mensagem alheia só pode mudar o status de leitura. ✔ | `docs/FIRESTORE_RULES.txt:101-115` | P/M |
| Validação de tipos e tamanhos nas coleções (users, boats, routes, chats, tracks); `isActive` também nas gravações das demais coleções. | regras | M |
| Storage: restringir tipos (sem SVG) ✔ e avaliar fotos legíveis só por autenticados com vínculo. | `docs/STORAGE_RULES.txt` | P |
| Ampliar `test/firebase_rules/rules.test.mjs` com os casos acima antes de mudar as regras. | testes | M |
| **Logout encerra o rastreamento** e limpa filas e preferências do usuário anterior. ✔ | `profile_screen.dart`, `map_screen.dart:320`, `passenger_home_screen.dart` | P |
| `android:allowBackup="false"` (o SQLite com trajetos vai para o backup do Google). ✔ também `dataExtractionRules` (Android 12+: backup e transferência entre aparelhos) | `AndroidManifest.xml` | P |
| Revisar permissões: `ACCESS_BACKGROUND_LOCATION` (há foreground service), `RECEIVE_BOOT_COMPLETED` e armazenamento legado sem uso. | `AndroidManifest.xml` | P/M |
| App Check, verificação de e-mail nas regras (`email_verified`) e restrição das API keys no console. | Firebase / app | M |
| LGPD (D5): aviso e consentimento antes do primeiro rastreamento; política de privacidade no app e no site; exclusão de conta em cascata; TTL nos trajetos. | app, site, Firebase | G |
| DEF-19: mascarar o CPF no perfil. Não registrar nome do usuário em logs (`location_provider.dart:208`). ✔ | telas, providers | P |
| iOS: incluir `NSCameraUsageDescription` e `NSPhotoLibraryUsageDescription` (a foto do barco derruba o app sem elas). ✔ só a galeria: o app não usa a câmera; o teste estático exige a chave da câmera se ela passar a ser usada | `ios/Runner/Info.plist` | P |
| Publicar regras e preencher o índice de CPFs (D7), depois de testar no emulador e num aparelho. | produção | P |

### Fase 2 — Rastreamento e sincronização (refazer)

Esta é a parte que vale reescrever: hoje existem duas filas offline (SQLite no serviço e SharedPreferences no `OfflineSyncService`, sem chamador), dois esquemas SQLite e duas verificações de conectividade.

| Item | Onde | Esforço |
| --- | --- | --- |
| Uma única fila SQLite e um único sincronizador, com trava contra execução concorrente, envio em `WriteBatch`, filtro por `userId` e sem aguardar a confirmação do servidor. | `core/services/background_tracking_service.dart`, `offline_sync_service.dart`, `local_database.dart` | G |
| Não aguardar `saveTripMeta` ao iniciar (offline o rastreamento não começa). ✔ | `location_provider.dart:212`, `firestore_datasource.dart:473` | P |
| Ao parar: encerrar o serviço primeiro e publicar "inativo" sem `await`. | `background_tracking_service.dart:370-382`, `location_provider.dart:275` | P |
| Sincronizar pendências ao abrir o app e ao reconectar, não só com o serviço ativo. | `location_repository.dart:87` | M |
| Expiração da posição ao vivo por timer e horário do servidor, não só quando chega snapshot. | `location_provider.dart:73-79` | P |
| Testes da nova sincronização no host (fila, trava, lote, troca de conta, offline/online) antes de remover a antiga. | `test/unit/` | M |

### Fase 3 — Estado e autenticação

**Situação em 27/12/2026:** troca de conta corrigida na branch `fix/troca-de-conta`: `AuthController` no lugar dos `FutureProvider` de login, logout e Google; uid derivado do stream do Firebase Auth (`currentUserIdProvider`, `watchedBoatIdProvider`, `trackedUsersProvider`); cache da sessão descartado quando entra outra conta; logout encerra a viagem em andamento (item da Fase 1). Na branch `fix/pacote-seguranca-estado`: iniciar viagem e enviar mensagem viraram métodos (`TrackingController.start`, `ChatController.send`); a mesma mensagem pode ser enviada de novo, uma falha não fica guardada e um segundo início com viagem em andamento é recusado. Trilha da tela de detalhe por barco e calendário sem `setState` de fora nem `context` após `await`. Na branch `fix/comandos-de-cadastro`: os comandos de cadastro também viraram métodos (`BoatController`, `RouteController`, `ScheduledTripController`); repetir a chamada, inclusive depois de uma falha sem internet, grava de novo. `updateUserProvider`, sem uso, foi removido. Um teste impede `FutureProvider.family<void, …>` nos providers. Cancelar viagem agendada passou a mostrar o erro em vez de falhar em silêncio.

Riscos residuais da correção: (a) o caminho real do logout com o serviço em segundo plano (decisão entre `isTrackingProvider` e `isRunning()`, timeout de 3 s) não tem teste no host e precisa ser conferido em aparelho; (b) no logout sem internet, a marcação de "inativo" da posição ao vivo fica na fila do Firestore e pode ser recusada depois que a conta sai — o efeito é limitado porque posições antigas são filtradas pela janela de recência; (c) a fila SQLite ainda não filtra `userId` (Fase 2).

| Item | Onde | Esforço |
| --- | --- | --- |
| Trocar os `FutureProvider` de login, logout e Google por métodos de um `Notifier`; o mesmo para iniciar/parar viagem e CRUDs. ✔ | `presentation/providers/auth_provider.dart:43-62` | M |
| Derivar o uid de um stream de autenticação, para que barcos, inbox e histórico reajam à troca de conta. | `auth_provider.dart:21`, `geofence_provider.dart:132`, `location_provider.dart:68` | P |
| `trip_live_detail_screen` mostra a trilha do barco seguido, não a de `widget.boatId`: usar provider por barco. ✔ | `trip_live_detail_screen.dart:47` | P |
| `context` usado após `await` sem `mounted`; `setState` fora de `State`. ✔ | `trip_calendar_screen.dart:112,128,542` | P |

### Fase 4 — Release e distribuição

| Item | Onde | Esforço |
| --- | --- | --- |
| Keystore de produção em GitHub Secrets e passo do CI que gera `android/key.properties` (✔ hoje o build release falha no CI). Conferir o backup da keystore local. | `.github/workflows/ci.yml`, `android/app/build.gradle.kts` | M |
| Trocar o `applicationId` (D2) junto com a nova chave. | `android/app/build.gradle.kts`, Firebase | M |
| Versão `1.1.0+2`, CHANGELOG com as correções da v1.1, promover `fix/aceite-v1.1` → `develop` → `release` → `main`. | `pubspec.yaml:5`, `CHANGELOG.md` | P |
| Distribuir pelo GitHub Releases (D6), com SHA-256 publicado; tirar o APK do git; o site aponta para o asset da release e lê a versão automaticamente. | `website/` | M |
| CT-COM-08 passa a comparar a versão do APK com a do app (hoje só confere se o arquivo existe). | `test/static/inspecao_configuracao_test.dart:99-102` | P |

### Fase 5 — Testes e CI

| Item | Onde | Esforço |
| --- | --- | --- |
| Job de regras do Firebase no CI (Node 20 + JDK 21, `npm ci && npm test`). ✔ Node 22; o job `release` depende dele | `ci.yml` | P |
| `flutter analyze` sem `--no-fatal-warnings`, `dart format --set-exit-if-changed`, Flutter com versão fixa, cache do Gradle, APK debug compilado em todo PR, lcov publicado. | `ci.yml` | M |
| Cobertura dos módulos críticos: `firestore_datasource` (0 %), `background_tracking_service` (0 %), `location_provider` (0 %), router e guards; depois telas do passageiro e chat. Meta inicial: 70 % em `data/` e `core/services/`. | `test/` | G |
| Testes de integração contra os emuladores do Firebase (Auth, Firestore, Storage) em vez do projeto real, com seção `emulators` no `firebase.json`. | `integration_test/`, `firebase.json` | M |
| Executar ou justificar os 24 casos bloqueados (permissões negadas/revogadas, segunda viagem, tela bloqueada, sessão de 2 h, inicialização a frio, APIs 24/30/33/34) e o teste com usuários + SUS (PROC-12). | aparelho, pessoas | G |
| Reduzir testes dependentes de tempo (`settle` com espera fixa; inserção de 5.000 pontos levou de 11 a 16 s). | `test/helpers/test_env.dart:105`, `test/unit/local_database_test.dart` | P |
| Fundir `test/gqs/` em `test/unit/` e corrigir os cabeçalhos que citam `testes/unit_test/`. | `test/gqs/` | P |

### Fase 6 — Qualidade e manutenção

| Item | Onde | Esforço |
| --- | --- | --- |
| Dividir arquivos grandes: `passenger_home_screen.dart` (1053 linhas), `trip_calendar_screen.dart` (703), `trip_live_detail_screen.dart` (603), `firestore_datasource.dart` (586, todos os domínios). | `presentation/screens/`, `data/datasources/` | M |
| Camadas: tirar o acesso direto ao Firestore de `scheduled_trip_provider.dart` ✔ (agora em `FirestoreDatasource`), criar repositório de chat, mover ETA e rota de `boat_provider.dart` para serviço. | providers | M |
| Consultas com `limit` e paginação; histórico por resumo de viagem em vez de baixar todos os pontos. | `firestore_datasource.dart:229,357,425,441,500,566` | M |
| Um único widget de camada de mapa, com atribuição do OpenStreetMap e `userAgentPackageName` correto. | `TileLayer` nas telas | P |
| Não bloquear o `runApp` com pedido de permissão e inicialização. | `main.dart:28,39` | P |
| `flutter_localizations` (date pickers em português), `Semantics`, fontes mínimas de 12 px, tooltips. | telas | M |
| Mensagens de erro amigáveis em vez de `$e` na tela; remover `catch (_) {}` silenciosos. | telas, datasources | P |
| Remover código morto (`OfflineSyncService.savePoint` e fila em SharedPreferences após a Fase 2, `stopTrackingProvider`, `markAsSynced` etc.). | vários | M |
| Atualizar dependências em lotes, cada lote com a suíte verde: Firebase (5 → 7), Riverpod (2 → 3), go_router (14 → 18), geolocator, notificações, connectivity_plus, google_sign_in, flutter_map, flutter_lints (2 → 6). Hoje `flutter analyze lib` mostra 97 avisos informativos (APIs depreciadas). | `pubspec.yaml` | G |

---

## 4. Ordem sugerida

1. **Fase 0** — rápido e reduz ruído para tudo o que vem depois.
2. **Fase 1 (regras e logout)** junto com a **Fase 3 (auth)** — são as falhas que expõem dados de pessoas.
3. **Fase 2** — reescrita da sincronização, protegida por testes novos antes de remover a antiga.
4. **Fase 4** — só distribuir a v1.1 depois de 1 a 3, com chave e `applicationId` definitivos.
5. **Fases 5 e 6** — contínuas; o job de regras no CI e o analyze fatal podem entrar já na Fase 0.

O que **não** vale refazer: models, validators, geofence, filtro de Kalman, router, tema e widgets. Pedem só ajustes pontuais.

---

## 5. Não verificado

- O estado real do Firebase em produção (regras publicadas, restrição das API keys, política de senha) não foi consultado.
- Os defeitos das Fases 2 e 3 vêm de leitura de código e do comportamento documentado do Firestore offline; precisam ser reproduzidos em aparelho.
- A falha do build release no CI vem da leitura do `build.gradle.kts` e do `ci.yml`; não houve execução do job nem consulta aos secrets.
- A branch `documentacao`, que é pública, não foi auditada em busca de dados pessoais em evidências.
- Telas lidas apenas em parte: detalhe e seleção de barco, cadastro, chat, detalhe da viagem e `map_widget`.
