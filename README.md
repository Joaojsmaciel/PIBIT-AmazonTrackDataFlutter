# AmazonTrackData

Aplicativo Flutter para rastreamento de embarcações fluviais na Amazônia. O barqueiro registra a embarcação e transmite a posição durante a viagem, inclusive sem internet: os pontos ficam numa fila local e sobem quando a conexão volta. O passageiro acompanha a embarcação no mapa, recebe avisos de chegada aos portos, conversa com o barqueiro e consulta a agenda de viagens.

Plataformas: Android (principal) e iOS.

## Tecnologias

- Flutter (Dart) com Riverpod e go_router
- Firebase Auth (e-mail e Google), Cloud Firestore e Storage
- GPS em segundo plano com `flutter_background_service` e `geolocator`, filtro de Kalman e geofence dos portos
- Fila offline em SQLite (`sqflite`)
- Mapa com `flutter_map` e OpenStreetMap
- Site de download em `website/` (React + Vite)

## Estrutura

| Pasta | Conteúdo |
| --- | --- |
| `lib/config/` | Tema e rotas |
| `lib/core/` | Constantes, erros, serviços (rastreamento, sincronização, geofence, notificações), validadores |
| `lib/data/` | Datasources (Firebase, SQLite, GPS), models e repositórios |
| `lib/presentation/` | Telas, widgets, diálogos e providers |
| `test/` | Testes de unidade, widget, inspeção e regras do Firebase (ver [test/README.md](test/README.md)) |
| `integration_test/` | Reteste em dispositivo contra o Firebase |
| `docs/` | Regras do Firestore e do Storage usadas no deploy; plano de melhorias |
| `tool/cpf_index/` | Script de preenchimento do índice de CPFs |
| `website/` | Página de download do APK |

## Como rodar

Pré-requisitos: Flutter 3.47 ou superior (testado com 3.50), Android SDK e um aparelho ou emulador Android.

```powershell
flutter pub get
flutter run
```

O app usa o projeto Firebase já configurado em `lib/firebase_options.dart` e `android/app/google-services.json`. Para usar outro projeto, gere esses arquivos com `flutterfire configure`.

### Build de release

O build release exige a chave de assinatura. Sem ela o build falha de propósito, em vez de sair assinado com a chave de depuração.

1. Copie `android/key.properties.example` para `android/key.properties` (ignorado pelo git) e preencha.
2. Guarde o keystore com backup fora do repositório: sem ele não é possível publicar atualizações.
3. `flutter build apk --release`

## Testes

```powershell
flutter test                         # unidade, widget e inspeção (253 testes)

cd test/firebase_rules               # regras do Firebase no emulador (Node 20+ e JDK 21)
npm install
npm test                             # 55 testes
```

Reteste em aparelho: veja o cabeçalho de [integration_test/reteste_v3_test.dart](integration_test/reteste_v3_test.dart). Ele usa o Firebase real e exige `--dart-define=QA_SENHA=<senha>`.

## Regras do Firebase

As regras ficam em `docs/FIRESTORE_RULES.txt` e `docs/STORAGE_RULES.txt`, e o `firebase.json` aponta o deploy para elas:

```powershell
firebase deploy --only firestore:rules,storage
```

Teste as mudanças com `test/firebase_rules` antes de publicar. Quando uma mudança de regra exige ajuste no app (como a consulta de posições ao vivo filtrada por barqueiro), distribua o app atualizado antes de publicar as regras.

## Branches e CI

- `main`: versão publicada. `release`: preparação de versão. `develop`: integração. Trabalho em `feature/*`, `fix/*` e `hotfix/*`.
- O GitHub Actions ([.github/workflows/ci.yml](.github/workflows/ci.yml)) roda análise estática, os testes Flutter e os testes de regras do Firebase (emulador) em todo push e PR para `develop`, `release` e `main`; compila o APK em `release` e `main` e cria a tag e a GitHub Release em `main`.
- Histórico de mudanças: [CHANGELOG.md](CHANGELOG.md).

## Documentação e trabalhos

A documentação do sistema e os trabalhos acadêmicos (requisitos, arquitetura, GQS, gerência de configuração, testes, artigo DTN, PIBITI e eventos) ficam na branch [`documentacao`](../../tree/documentacao).

O plano de melhorias atual está em [docs/PLANO_DE_MELHORIAS.md](docs/PLANO_DE_MELHORIAS.md).
