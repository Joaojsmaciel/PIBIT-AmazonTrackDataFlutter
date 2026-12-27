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
