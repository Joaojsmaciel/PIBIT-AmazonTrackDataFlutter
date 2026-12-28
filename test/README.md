# Suíte de testes — AmazonTrackData (RRT-ATD-001 v3.0)

Implementa os casos de teste do EAPT-ATD-001 que podem ser executados sem dispositivo (níveis U, W, R e E).
Cada teste é nomeado com o identificador do caso (`CT-xxx-nn`).

| Pasta | Conteúdo | Testes |
|---|---|---:|
| `gqs/` | Testes herdados de Gestão da Qualidade de Software (modelos e validadores) | 105 |
| `unit/` | Validadores, modelos, geofencing, SQLite, repositórios e sincronização offline | 105 |
| `widget/` | Telas de login, cadastro e embarcação; diretrizes de acessibilidade | 16 |
| `static/` | Inspeção de código e configuração (logs, segredos, assinatura, TLS, regras, web) | 8 |
| `firebase_rules/` | Regras Firestore/Storage no Firebase Emulator (vigentes de `docs/`; `RULES=proposta` avalia a proposta da v2.0, mantida como registro e que reprova os casos novos) | 55 |
| `helpers/` | Ambiente de host (`test_env.dart`) e dublês de Firebase/GPS (`fakes.dart`) | — |

## Pré-requisitos

- Flutter 3.47 ou superior (`flutter pub get` na raiz do repositório; usa `sqflite_common_ffi` de `dev_dependencies`).
- Para as regras: Node.js 20 ou superior e JDK 21 (exigido pelo `firebase-tools` 14).

## Execução

Na raiz do repositório (PowerShell):

```powershell
# Flutter (unitários, widget e inspeção) — também roda no CI
flutter test

# Regras Firebase (Node e JDK 21) — também roda no CI
cd test/firebase_rules
npm install
npm test                           # regras vigentes de docs/*.txt
$env:RULES = "proposta"; npm test  # regras propostas desta pasta
```

O relatório do Trabalho 3 (RRT-ATD-001), com os resultados registrados da execução, está na branch `documentacao`.

## Observações

- No Windows, `flutter analyze` falha em caminhos com acentos (Dart 3.13). Use uma unidade temporária: `subst T: <repositório>` e analise `T:\<nome curto da pasta>\...`.
- Na versão 1.0.0+1 (v2.0 do relatório) havia 23 falhas em Flutter e 8 nas regras, todas ligadas a DEF-01 a DEF-18. Com as correções da branch `fix/aceite-v1.1` (v3.0), a suíte inteira é aprovada: 234 testes Flutter e 27 de regras. Depois da Fase 3 (troca de conta) e da Fase 1 (regras de localização, CPF, conversas e resumos), são 241 testes Flutter e 55 de regras. Com o pacote de privacidade e estado (trilha por barco, comandos de viagem e chat, CPF mascarado, backup desligado), são 253 testes Flutter; com os comandos de cadastro, 262.
