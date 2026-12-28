// Trilha ao vivo por embarcação, comandos que precisam executar a cada chamada
// (envio de mensagem) e CPF mascarado no perfil.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:amazon_track_data/core/validators/validators.dart';
import 'package:amazon_track_data/data/datasources/local_database.dart';
import 'package:amazon_track_data/data/models/chat_message.dart';
import 'package:amazon_track_data/data/models/location_model.dart';
import 'package:amazon_track_data/data/models/tracked_user_model.dart';
import 'package:amazon_track_data/data/repositories/location_repository.dart';
import 'package:amazon_track_data/presentation/providers/auth_provider.dart';
import 'package:amazon_track_data/presentation/providers/chat_provider.dart';
import 'package:amazon_track_data/presentation/providers/geofence_provider.dart';
import 'package:amazon_track_data/presentation/providers/location_provider.dart';
import 'package:amazon_track_data/presentation/providers/service_provider.dart';

import '../helpers/fakes.dart';

/// Firestore em memória com pontos por viagem e registro das mensagens.
class _Firestore extends FakeFirestoreDatasource {
  final List<ChatMessage> enviadas = [];
  int falhasNoEnvio = 0;

  @override
  Stream<List<LocationModel>> getUserTripPointsStream(
          String userId, String tripId) =>
      Stream.value([
        for (final p in tracks[userId] ?? const <LocationModel>[])
          if (p.tripId == tripId) p,
      ]);

  @override
  Future<void> sendChatMessage(ChatMessage message) async {
    if (falhasNoEnvio > 0) {
      falhasNoEnvio--;
      throw Exception('sem conexão');
    }
    enviadas.add(message);
  }
}

LocationModel _ponto(String userId, String tripId, double lat) => LocationModel(
      userId: userId,
      tripId: tripId,
      latitude: lat,
      longitude: -60,
      speed: 1,
      accuracy: 5,
      timestamp: 1,
      userType: 'barqueiro',
      userName: '',
    );

TrackedUserModel _aoVivo(String userId, String boatId, String tripId) =>
    TrackedUserModel(
      userId: userId,
      userName: '',
      userType: 'barqueiro',
      latitude: -3,
      longitude: -60,
      speed: 1,
      accuracy: 5,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      tripId: tripId,
      boatId: boatId,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Firestore firestore;
  late ProviderContainer container;

  Future<void> eventos() => Future<void>.delayed(Duration.zero);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    firestore = _Firestore()
      ..tracks['barqueiroA'] = [
        _ponto('barqueiroA', 'tA', -3.1),
        _ponto('barqueiroA', 'tA', -3.2),
      ]
      ..tracks['barqueiroB'] = [_ponto('barqueiroB', 'tB', -2.5)];

    container = ProviderContainer(overrides: [
      currentUserIdProvider.overrideWithValue('passageiro'),
      firestoreDatasourceProvider.overrideWithValue(firestore),
      trackedUsersProvider.overrideWith((ref) => Stream.value([
            _aoVivo('barqueiroA', 'barcoA', 'tA'),
            _aoVivo('barqueiroB', 'barcoB', 'tB'),
          ])),
      locationRepositoryProvider.overrideWithValue(LocationRepository(
        firestoreDatasource: firestore,
        geolocatorDatasource: FakeGeolocatorDatasource(),
        localDatabaseService: LocalDatabaseService(),
      )),
    ]);
    addTearDown(container.dispose);
  });

  Future<List<LatLng>> trilha(String boatId) async {
    final sub = container.listen(boatTrailProvider(boatId), (_, __) {});
    addTearDown(sub.close);
    await container.read(trackedUsersProvider.future);
    await eventos();
    return container.read(boatTrailProvider(boatId).future);
  }

  group('trilha ao vivo', () {
    test('cada embarcação mostra os pontos da própria viagem', () async {
      expect((await trilha('barcoA')).map((p) => p.latitude), [-3.1, -3.2]);
      expect((await trilha('barcoB')).map((p) => p.latitude), [-2.5]);
    });

    test('embarcação sem viagem ao vivo não tem trilha', () async {
      expect(await trilha('barcoSemViagem'), isEmpty);
    });

    test('detalhe de outro barco não usa a trilha do barco acompanhado',
        () async {
      container.listen(watchedBoatTrailProvider, (_, __) {});
      await container
          .read(watchedBoatIdProvider.notifier)
          .setWatchedBoat('barcoA');

      // A tela de detalhe do barco B lê boatTrailProvider('barcoB').
      expect((await trilha('barcoB')).map((p) => p.latitude), [-2.5]);
      await eventos();
      expect(
        container
            .read(watchedBoatTrailProvider)
            .valueOrNull
            ?.map((p) => p.latitude),
        [-3.1, -3.2],
      );
    });

    test('sem barco acompanhado, a trilha do passageiro fica vazia', () {
      expect(container.read(watchedBoatTrailProvider).valueOrNull, isEmpty);
    });
  });

  group('envio de mensagem', () {
    ChatController chat() => container.read(chatControllerProvider);

    test('o mesmo texto na mesma conversa é enviado duas vezes', () async {
      await chat().send(chatId: 'a_b', text: 'ok', senderName: 'P');
      await chat().send(chatId: 'a_b', text: 'ok', senderName: 'P');
      expect(firestore.enviadas, hasLength(2));
    });

    test('depois de uma falha, reenviar tenta de novo', () async {
      firestore.falhasNoEnvio = 1;
      await expectLater(
        chat().send(chatId: 'a_b', text: 'oi', senderName: 'P'),
        throwsException,
      );
      await chat().send(chatId: 'a_b', text: 'oi', senderName: 'P');
      expect(firestore.enviadas.single.text, 'oi');
      expect(firestore.enviadas.single.senderId, 'passageiro');
    });
  });

  group('CPF no perfil', () {
    test('mostra só os dígitos do meio', () {
      expect(Validators.maskCPF('52998224725'), '***.982.247-**');
      expect(Validators.maskCPF('529.982.247-25'), '***.982.247-**');
    });

    test('valor fora do formato não aparece', () {
      expect(Validators.maskCPF('123'), '***.***.***-**');
    });
  });
}
