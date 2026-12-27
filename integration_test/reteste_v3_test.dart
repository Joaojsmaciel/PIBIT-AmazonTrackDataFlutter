// Reteste em dispositivo da v3.0 (RRT-ATD-001, seção 10) — Firebase real.
//
// Executar com o aparelho conectado, em duas fases:
//   flutter test integration_test/reteste_v3_test.dart -d <id> --dart-define=FASE=pre --dart-define=QA_SENHA=<senha>
//     (regras antigas ainda publicadas: valida o app corrigido)
//   flutter test integration_test/reteste_v3_test.dart -d <id> --dart-define=FASE=pos --dart-define=QA_SENHA=<senha>
//     (após publicar docs/FIRESTORE_RULES.txt e STORAGE_RULES.txt)
// A senha não fica no repositório; use a mesma nas duas fases e na limpeza.
//
// Massa de teste: contas qa-v3-<execução>-*@teste.example e CPFs sintéticos
// válidos. O próprio teste remove o que as regras permitem ao dono; o que
// restar é listado em linhas "QA_CLEANUP|<caminho>" para remoção pelo
// Firebase CLI (firebase firestore:delete).
//
// Pré-requisito: permissão de notificações concedida ao app
// (adb shell pm grant com.example.amazontrackdata android.permission.POST_NOTIFICATIONS).

import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:amazon_track_data/config/theme.dart';
import 'package:amazon_track_data/core/constants/firestore_paths.dart';
import 'package:amazon_track_data/core/errors/failures.dart';
import 'package:amazon_track_data/core/services/geofence_service.dart';
import 'package:amazon_track_data/core/services/notification_service.dart';
import 'package:amazon_track_data/core/services/offline_sync_service.dart';
import 'package:amazon_track_data/data/datasources/firebase_auth_datasource.dart';
import 'package:amazon_track_data/data/datasources/firebase_storage_datasource.dart';
import 'package:amazon_track_data/data/datasources/firestore_datasource.dart';
import 'package:amazon_track_data/data/datasources/local_database.dart';
import 'package:amazon_track_data/data/models/boat_model.dart';
import 'package:amazon_track_data/data/models/chat_message.dart';
import 'package:amazon_track_data/data/models/location_model.dart';
import 'package:amazon_track_data/data/models/user_model.dart';
import 'package:amazon_track_data/data/repositories/auth_repository.dart';
import 'package:amazon_track_data/firebase_options.dart';
import 'package:amazon_track_data/presentation/screens/login_screen.dart';

const _fase = String.fromEnvironment('FASE', defaultValue: 'pre');
const _pos = _fase == 'pos';
final _exec = DateTime.now().millisecondsSinceEpoch;
// Senha das contas descartáveis da execução: --dart-define=QA_SENHA=<senha>.
const _senha = String.fromEnvironment('QA_SENHA');

String _email(String papel) => 'qa-v3-$_exec-$papel@teste.example';

/// CPF sintético válido (dígitos verificadores corretos), único por execução.
String _cpf(int semente) {
  final r = Random(_exec + semente);
  final d = List.generate(9, (_) => r.nextInt(10));
  int dv(List<int> n) {
    var s = 0;
    for (var i = 0; i < n.length; i++) {
      s += n[i] * (n.length + 1 - i);
    }
    final m = (s * 10) % 11;
    return m == 10 ? 0 : m;
  }

  d.add(dv(d));
  d.add(dv(d));
  return d.join();
}

final _auth = FirebaseAuth.instance;
final _db = FirebaseFirestore.instance;
final _repo = AuthRepository(
  authDatasource: FirebaseAuthDatasource(),
  firestoreDatasource: FirestoreDatasource(),
);

/// uid por papel ('a' barqueiro, 'b' passageiro, 'c' conta inativa).
final Map<String, String> _uids = {};
final Set<String> _residuos = {};

Future<void> _entrar(String papel) async {
  await _auth.signOut();
  await _auth.signInWithEmailAndPassword(email: _email(papel), password: _senha);
}

Future<String> _cadastrar(String papel, String cpf, UserType tipo) async {
  await _auth.signOut();
  await _repo.signUp(
    email: _email(papel),
    password: _senha,
    fullName: 'QA v3 ${papel.toUpperCase()}',
    cpf: cpf,
    userType: tipo,
  );
  final uid = _auth.currentUser!.uid;
  _uids[papel] = uid;
  _residuos
    ..add('${FirestorePaths.usersCollection}/$uid')
    ..add('${FirestorePaths.cpfsCollection}/$cpf');
  _donoCpf['${FirestorePaths.cpfsCollection}/$cpf'] = uid;
  return uid;
}

/// Executa uma etapa de limpeza sem interromper as demais.
Future<bool> _tentar(Future<void> Function() op) async {
  try {
    await op();
    return true;
  } catch (e) {
    // ignore: avoid_print
    print('QA_AVISO|$e');
    return false;
  }
}

/// uid dono de um caminho cpfs/{cpf} registrado nesta execução.
final Map<String, String> _donoCpf = {};
String? _cpfDe(String caminho) => _donoCpf[caminho];

Future<void> _negado(Future<Object?> Function() op, String motivo) async {
  try {
    await op();
    fail('operação permitida, esperado permission-denied: $motivo');
  } on FirebaseException catch (e) {
    expect(e.code, anyOf('permission-denied', 'unauthorized'), reason: motivo);
  } on Failure catch (e) {
    expect(e.code, anyOf('permission-denied', 'unauthorized'), reason: motivo);
  }
}

/// --dart-define=LIMPAR=<execução>: remove a massa de uma execução anterior
/// (o que as regras vigentes permitem ao dono) e as credenciais de teste.
const _limpar = String.fromEnvironment('LIMPAR');

Future<void> _limparExecucao(String exec) async {
  final uids = <String, String>{};
  for (final papel in ['a', 'b', 'c', 'd']) {
    try {
      await _auth.signOut();
      await _auth.signInWithEmailAndPassword(
          email: 'qa-v3-$exec-$papel@teste.example', password: _senha);
      uids[papel] = _auth.currentUser!.uid;
    } catch (_) {}
  }
  final a = uids['a'], b = uids['b'];
  for (final papel in uids.keys) {
    final uid = uids[papel]!;
    await _auth.signOut();
    await _auth.signInWithEmailAndPassword(
        email: 'qa-v3-$exec-$papel@teste.example', password: _senha);
    final perfil = _db.doc('${FirestorePaths.usersCollection}/$uid');
    final cpf = (await perfil.get()).data()?['cpf'] as String? ?? '';
    if (papel == 'a') {
      await _tentar(() => FirebaseStorage.instance.ref('boat_images/qa-v3-$exec.jpg').delete());
      await _tentar(() => _db.doc('${FirestorePaths.boatsCollection}/qa-v3-$exec').delete());
      await _tentar(() => _db.doc('${FirestorePaths.locationTracksPath(uid)}/$exec').delete());
      await _tentar(() => _db.doc('${FirestorePaths.livePositionsCollection}/$uid').delete());
      if (b != null) {
        final chat = '${FirestorePaths.chatsCollection}/${([a!, b]..sort()).join('_')}';
        await _tentar(() => _db.doc('$chat/messages/m-$exec').delete());
        if (!await _tentar(() => _db.doc(chat).delete())) print('QA_CLEANUP|$chat');
      }
    }
    if (cpf.isNotEmpty &&
        !await _tentar(() => _db.doc('${FirestorePaths.cpfsCollection}/$cpf').delete())) {
      print('QA_CLEANUP|${FirestorePaths.cpfsCollection}/$cpf');
    }
    if (!await _tentar(() => perfil.delete())) print('QA_CLEANUP|${perfil.path}');
    await _tentar(() => _auth.currentUser!.delete());
    print('QA_LIMPO|$papel');
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (_senha.length < 8) {
    throw StateError(
        'Informe a senha das contas de teste: --dart-define=QA_SENHA=<senha com 8+ caracteres>');
  }

  if (_limpar.isNotEmpty) {
    testWidgets('limpeza da execução $_limpar', (_) async {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      await _limparExecucao(_limpar);
    });
    return;
  }

  setUpAll(() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await NotificationService().initialize();
    // ignore: avoid_print
    print('Reteste v3 — fase $_fase — execução $_exec');
  });

  group('Autenticação no Firebase real', () {
    testWidgets('CT-AUT-01 cadastro grava perfil e reserva o CPF', (_) async {
      final cpfA = _cpf(1);
      final uid = await _cadastrar('a', cpfA, UserType.barqueiro);
      final perfil = await _db.doc('${FirestorePaths.usersCollection}/$uid').get();
      expect(perfil.get('userType'), 'barqueiro');
      final reserva = await _db.doc('${FirestorePaths.cpfsCollection}/$cpfA').get();
      expect(reserva.get('uid'), uid);
      await _cadastrar('b', _cpf(2), UserType.passageiro);
    });

    testWidgets('CT-AUT-03 CPF repetido é recusado sem deixar conta órfã',
        (_) async {
      await _auth.signOut();
      await expectLater(
        _repo.signUp(
          email: _email('d'),
          password: _senha,
          fullName: 'QA v3 D',
          cpf: _cpf(1), // CPF de A
          userType: UserType.passageiro,
        ),
        throwsA(isA<ValidationFailure>()
            .having((f) => f.code, 'code', 'cpf-already-in-use')),
      );
      expect(_auth.currentUser, isNull);
      // A credencial foi removida: o mesmo e-mail se cadastra com outro CPF.
      await _cadastrar('d', _cpf(4), UserType.passageiro);
    });

    testWidgets('CT-SEG-05 conta inativa não inicia sessão (DEF-10)',
        (_) async {
      final uid = await _cadastrar('c', _cpf(3), UserType.passageiro);
      final ref = _db.doc('${FirestorePaths.usersCollection}/$uid');
      if (_pos) {
        // Regras publicadas: o próprio usuário não altera isActive (CT-SEG-08).
        await _negado(() => ref.update({'isActive': false}),
            'usuário desativando/reativando a própria conta');
        return;
      }
      await ref.update({'isActive': false});
      await _auth.signOut();
      await expectLater(
        _repo.signIn(email: _email('c'), password: _senha),
        throwsA(isA<FirebaseAuthFailure>()
            .having((f) => f.code, 'code', 'user-disabled')),
      );
      expect(_auth.currentUser, isNull);
    });

    testWidgets('CT-AUT-05 senha errada: mensagem em português (DEF-13)',
        (tester) async {
      await _auth.signOut();
      final router = GoRouter(initialLocation: '/login', routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/map', builder: (_, __) => const Text('MAPA')),
        GoRoute(path: '/passenger-home', builder: (_, __) => const Text('PASSAGEIRO')),
        GoRoute(path: '/signup', builder: (_, __) => const Text('CADASTRO')),
      ]);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
      ));
      await tester.pumpAndSettle();
      final campos = find.byType(TextField);
      await tester.enterText(campos.at(0), _email('a'));
      await tester.enterText(campos.at(1), 'errada123');
      await tester.tap(find.text('Entrar'));
      for (var i = 0; i < 40 && find.byType(SnackBar).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 250));
      }
      final texto = (tester.widget<SnackBar>(find.byType(SnackBar)).content as Text).data!;
      // ignore: avoid_print
      print('CT-AUT-05 mensagem exibida: "$texto"');
      expect(texto, isNot(contains('Failure(')));
      expect(texto, isNot(contains('code:')));
      expect(texto, anyOf('E-mail ou senha incorretos.',
          'Muitas tentativas seguidas. Aguarde alguns minutos e tente novamente.'));
      expect(find.text('MAPA'), findsNothing);
    });
  });

  group('Regras de segurança em produção', () {
    testWidgets('CT-SEG-01 perfil alheio (com CPF) não é lido', (_) async {
      await _entrar('a');
      final proprio = await _db.doc('${FirestorePaths.usersCollection}/${_uids['a']}').get();
      expect(proprio.exists, isTrue);
      final alheio = _db.doc('${FirestorePaths.usersCollection}/${_uids['b']}');
      if (_pos) {
        await _negado(() => alheio.get(), 'A lendo o perfil de B');
      } else {
        expect((await alheio.get()).exists, isTrue,
            reason: 'regras antigas ainda liberam (DEF-01 em produção)');
      }
    });

    testWidgets('CT-HCH-01/04 conversa e caixa de entrada do barqueiro',
        (_) async {
      final a = _uids['a']!, b = _uids['b']!;
      final chatId = ([a, b]..sort()).join('_');
      _residuos.add('${FirestorePaths.chatsCollection}/$chatId');
      await _entrar('b');
      await FirestoreDatasource().sendChatMessage(ChatMessage(
        id: 'm-$_exec',
        chatId: chatId,
        senderId: b,
        senderName: 'QA v3 B',
        text: 'Que horas sai a lancha?',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ));
      await _entrar('a');
      final inbox = await FirestoreDatasource()
          .watchBarqueiroChatInbox(a)
          .first
          .timeout(const Duration(seconds: 20));
      expect(inbox.map((c) => c.chatId), contains(chatId));
      if (_pos) {
        await _entrar('d');
        await _negado(
            () => _db.collection('${FirestorePaths.chatsCollection}/$chatId/messages').get(),
            'terceiro lendo a conversa A–B');
      }
    });

    testWidgets('CT-EMB-06/CT-SEG-06 foto da embarcação só pelo dono',
        (_) async {
      await _entrar('a');
      final boatId = 'qa-v3-$_exec';
      _residuos.add('${FirestorePaths.boatsCollection}/$boatId');
      await FirestoreDatasource().createBoat(BoatModel(
        id: boatId,
        ownerId: _uids['a']!,
        ownerName: 'QA v3 A',
        name: 'QA Lancha v3',
        routes: const [],
        type: 'Lancha',
        capacity: 10,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ));
      final dir = await getTemporaryDirectory();
      final foto = File('${dir.path}/qa_v3.jpg')
        ..writeAsBytesSync([0xff, 0xd8, 0xff, 0xe0, 0, 0x10, 0x4a, 0x46, 0x49, 0x46]);
      if (!_pos) {
        // Regra de Storage antiga cobre só imagens_embarcacoes/: o dono não
        // consegue enviar a foto (DEF-02 ainda em produção).
        await _negado(
            () => FirebaseStorageDatasource()
                .uploadBoatImage(imageFile: foto, boatId: boatId),
            'DEF-02: dono enviando foto em boat_images/');
        return;
      }
      final url = await FirebaseStorageDatasource()
          .uploadBoatImage(imageFile: foto, boatId: boatId);
      expect(url, startsWith('https://'));
      if (_pos) {
        await _entrar('b');
        await _negado(
            () => FirebaseStorage.instance
                .ref('boat_images/$boatId.jpg')
                .putFile(foto),
            'B substituindo a foto da embarcação de A');
        await _entrar('b');
        await _negado(
            () => _db.doc('${FirestorePaths.boatsCollection}/$boatId').update({'name': 'x'}),
            'B editando a embarcação de A');
      }
    });

    testWidgets('CT-HCH-10 rastreamento grava só no próprio histórico',
        (_) async {
      await _entrar('a');
      final ponto = LocationModel(
        userId: _uids['a']!,
        tripId: 'qa-v3-$_exec',
        boatId: 'qa-v3-$_exec',
        latitude: -3.148781,
        longitude: -58.449257,
        speed: 3,
        accuracy: 8,
        timestamp: _exec,
        userType: 'barqueiro',
        userName: 'QA v3 A',
      );
      await FirestoreDatasource().saveLocation(ponto);
      await FirestoreDatasource().updateLivePosition(ponto);
      _residuos
        ..add('${FirestorePaths.locationTracksPath(_uids['a']!)}/$_exec')
        ..add('${FirestorePaths.livePositionsCollection}/${_uids['a']}');
      if (_pos) {
        await _entrar('b');
        await _negado(
            () => _db.doc('${FirestorePaths.locationTracksPath(_uids['a']!)}/1').set({'userId': _uids['a']}),
            'B gravando no histórico de A');
      }
    });
  });

  group('Aparelho: fila offline, leituras e alertas', () {
    testWidgets('CT-OFF-09 contador inclui a fila SQLite do rastreamento (DEF-04)'
        ' e CT-RAS-11 leitura inválida é descartada (DEF-07)', (_) async {
      final db = LocalDatabaseService();
      final svc = OfflineSyncService();
      final antes = await svc.getPendingCount();
      const base = 978307200000; // 01/01/2001: não colide com dados reais
      LocationModel p(int i, {double lat = -3.1}) => LocationModel(
            userId: 'qa-v3-local',
            tripId: 'qa',
            latitude: lat,
            longitude: -58.4,
            speed: 0,
            accuracy: 5,
            timestamp: base + i,
            userType: 'barqueiro',
            userName: 'QA',
          );
      for (var i = 0; i < 3; i++) {
        expect(await db.insertLocation(p(i)), isTrue);
      }
      expect(await db.insertLocation(p(9, lat: 95)), isFalse);
      expect(await svc.getPendingCount(), antes + 3);
      for (var i = 0; i < 3; i++) {
        await db.markAsSyncedById('qa-v3-local_${base + i}');
      }
      await db.deleteOlderThan(base + 10);
      expect(await svc.getPendingCount(), antes);
    });

    testWidgets('CT-GEO-03/09 alertas reais de aproximação, atracação e saída'
        ' (DEF-05)', (_) async {
      const lat = -3.148781, lng = -58.449257, mPorGrau = 111319.49;
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.cancelAll();
      final geo = GeofenceService()
        ..disableNotifications()
        ..enableNotifications();
      for (final d in [2000.0, 1000, 600, 240, 100, 600, 1500]) {
        geo.updatePosition(lat + d / mPorGrau, lng, 3);
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
      final titulos = (await plugin.getActiveNotifications())
          .map((n) => n.title)
          .toList();
      // ignore: avoid_print
      print('CT-GEO notificações ativas: $titulos');
      expect(titulos, containsAll(
          ['Aproximando-se do Porto', 'Atracado no Porto', 'Saiu do Porto']));
      expect(titulos.where((t) => t == 'Aproximando-se do Porto'), hasLength(1),
          reason: 'saída do porto não anuncia aproximação');
      geo.disableNotifications();
    });
  });

  tearDownAll(() async {
    // Remove o que o dono pode remover e apaga as credenciais de teste.
    for (final papel in _uids.keys) {
      try {
        await _entrar(papel);
        final uid = _uids[papel]!;
        if (papel == 'a') {
          await _tentar(() => FirebaseStorage.instance
              .ref('boat_images/qa-v3-$_exec.jpg')
              .delete());
          for (final r in [
            '${FirestorePaths.locationTracksPath(uid)}/$_exec',
            '${FirestorePaths.livePositionsCollection}/$uid',
            '${FirestorePaths.boatsCollection}/qa-v3-$_exec',
          ]) {
            if (await _tentar(() => _db.doc(r).delete())) _residuos.remove(r);
          }
        }
        if (!_pos) {
          // Regras antigas: o próprio cliente remove o restante da massa.
          final meus = _residuos
              .where((r) => r.endsWith('/$uid') || _cpfDe(r) == uid)
              .toList();
          for (final r in meus) {
            if (await _tentar(() => _db.doc(r).delete())) _residuos.remove(r);
          }
          final chats = _residuos
              .where((r) => r.startsWith(FirestorePaths.chatsCollection))
              .toList();
          for (final c in chats) {
            await _tentar(() => _db.doc('$c/messages/m-$_exec').delete());
            if (await _tentar(() => _db.doc(c).delete())) _residuos.remove(c);
          }
        }
        await _auth.currentUser?.delete();
      } catch (e) {
        // ignore: avoid_print
        print('QA_AVISO|limpeza de $papel: $e');
      }
    }
    for (final r in _residuos) {
      // ignore: avoid_print
      print('QA_CLEANUP|$r');
    }
  });
}
