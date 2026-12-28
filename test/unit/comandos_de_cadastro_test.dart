// Comandos de cadastro (embarcação, rota, viagem agendada): cada chamada
// executa de novo, inclusive com os mesmos dados e depois de uma falha, e as
// listas que dependem deles são recarregadas.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:amazon_track_data/data/datasources/firebase_storage_datasource.dart';
import 'package:amazon_track_data/data/models/boat_model.dart';
import 'package:amazon_track_data/data/models/route_model.dart';
import 'package:amazon_track_data/data/models/scheduled_trip.dart';
import 'package:amazon_track_data/presentation/providers/auth_provider.dart';
import 'package:amazon_track_data/presentation/providers/boat_provider.dart';
import 'package:amazon_track_data/presentation/providers/route_provider.dart';
import 'package:amazon_track_data/presentation/providers/scheduled_trip_provider.dart';
import 'package:amazon_track_data/presentation/providers/service_provider.dart';

import '../helpers/fakes.dart';

/// Firestore em memória para os cadastros, com falhas sob demanda.
class _Firestore extends FakeFirestoreDatasource {
  final List<String> gravacoes = [];
  final Map<String, ScheduledTrip> viagens = {};
  int falhas = 0;
  int leiturasBarcos = 0;
  int leiturasViagensDoDono = 0;
  int leiturasProximasViagens = 0;
  int _ids = 0;

  void _gravar(String o) {
    if (falhas > 0) {
      falhas--;
      throw Exception('sem conexão');
    }
    gravacoes.add(o);
  }

  @override
  Future<void> createBoat(BoatModel boat) async => _gravar('criar ${boat.id}');

  @override
  Future<void> updateBoat(BoatModel boat) async =>
      _gravar('editar ${boat.id}');

  @override
  Future<void> deleteBoat(String boatId) async => _gravar('excluir $boatId');

  @override
  Future<List<BoatModel>> getUserBoats(String userId) async {
    leiturasBarcos++;
    return const [];
  }

  @override
  Future<void> createRoute(RouteModel route) async =>
      _gravar('rota ${route.id}');

  @override
  Future<List<RouteModel>> getAllRoutes() async => const [];

  @override
  String newScheduledTripId() => 'v${++_ids}';

  @override
  Future<void> saveScheduledTrip(ScheduledTrip trip) async {
    _gravar('agendar ${trip.id}');
    viagens[trip.id] = trip;
  }

  @override
  Future<void> cancelScheduledTrip(String tripId) async =>
      _gravar('cancelar $tripId');

  @override
  Future<List<ScheduledTrip>> getScheduledTripsByOwner(String ownerId) async {
    leiturasViagensDoDono++;
    return viagens.values.where((t) => t.ownerId == ownerId).toList();
  }

  @override
  Future<List<ScheduledTrip>> getUpcomingScheduledTrips(int afterMs) async {
    leiturasProximasViagens++;
    return const [];
  }
}

/// A foto não é enviada nestes testes; o Storage só remove a imagem ao excluir.
class _Storage implements FirebaseStorageDatasource {
  @override
  Future<void> deleteBoatImage(String boatId) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _barco = BoatModel(
  id: 'b1',
  ownerId: 'barqueiro',
  ownerName: 'Barqueiro',
  name: 'Estrela',
  routes: [],
  type: 'Recreio',
  createdAt: 1,
);

ScheduledTrip _viagem({String id = '', int createdAt = 0}) => ScheduledTrip(
      id: id,
      boatId: 'b1',
      boatName: 'Estrela',
      ownerId: 'barqueiro',
      ownerName: 'Barqueiro',
      departurePoint: 'Itacoatiara',
      arrivalPoint: 'Manaus',
      stops: const [],
      departureDateMs: DateTime(2027).millisecondsSinceEpoch,
      notes: '',
      createdAt: createdAt,
    );

void main() {
  late _Firestore firestore;
  late ProviderContainer container;

  setUp(() {
    firestore = _Firestore();
    container = ProviderContainer(overrides: [
      currentUserIdProvider.overrideWithValue('barqueiro'),
      firestoreDatasourceProvider.overrideWithValue(firestore),
      firebaseStorageDatasourceProvider.overrideWithValue(_Storage()),
    ]);
    addTearDown(container.dispose);
  });

  group('embarcação', () {
    BoatController barcos() => container.read(boatControllerProvider);

    test('excluir de novo depois de uma falha executa outra vez', () async {
      firestore.falhas = 1;
      await expectLater(barcos().delete('b1'), throwsException);
      await barcos().delete('b1');
      expect(firestore.gravacoes, ['excluir b1']);
    });

    test('criar e editar com os mesmos dados gravam a cada chamada',
        () async {
      firestore.falhas = 1;
      await expectLater(barcos().create(_barco), throwsException);
      await barcos().create(_barco);
      await barcos().update(_barco);
      await barcos().update(_barco);
      expect(firestore.gravacoes, ['criar b1', 'editar b1', 'editar b1']);
    });

    test('a lista de embarcações é recarregada depois de gravar', () async {
      container.listen(userBoatsProvider, (_, __) {});
      await container.read(userBoatsProvider.future);
      expect(firestore.leiturasBarcos, 1);

      await barcos().update(_barco);
      await container.read(userBoatsProvider.future);
      expect(firestore.leiturasBarcos, 2);
    });
  });

  group('rota', () {
    test('a mesma rota é gravada de novo depois de uma falha', () async {
      final rota = RouteModel.fromMap(const {'id': 'r1', 'name': 'Rota'});
      firestore.falhas = 1;
      await expectLater(
          container.read(routeControllerProvider).create(rota),
          throwsException);
      await container.read(routeControllerProvider).create(rota);
      expect(firestore.gravacoes, ['rota r1']);
    });
  });

  group('viagem agendada', () {
    ScheduledTripController viagens() =>
        container.read(scheduledTripControllerProvider);

    test('cria com id novo e data de criação atual', () async {
      final antes = DateTime.now().millisecondsSinceEpoch;
      await viagens().create(_viagem(id: 'ignorado', createdAt: 0));
      final salva = firestore.viagens.values.single;
      expect(salva.id, 'v1');
      expect(salva.createdAt, greaterThanOrEqualTo(antes));
      expect(salva.departurePoint, 'Itacoatiara');
    });

    test('cancelar de novo depois de uma falha executa outra vez', () async {
      firestore.falhas = 1;
      await expectLater(viagens().cancel('v9'), throwsException);
      await viagens().cancel('v9');
      expect(firestore.gravacoes, ['cancelar v9']);
    });

    test('as listas de viagens são recarregadas depois de agendar', () async {
      container.listen(myScheduledTripsProvider, (_, __) {});
      container.listen(upcomingTripsProvider, (_, __) {});
      expect(await container.read(myScheduledTripsProvider.future), isEmpty);
      await container.read(upcomingTripsProvider.future);

      await viagens().create(_viagem());
      expect(
          await container.read(myScheduledTripsProvider.future), hasLength(1));
      expect(firestore.leiturasViagensDoDono, 2);
      await container.read(upcomingTripsProvider.future);
      expect(firestore.leiturasProximasViagens, 2);
    });

    test('as listas de viagens são recarregadas depois de cancelar', () async {
      container.listen(upcomingTripsProvider, (_, __) {});
      await container.read(upcomingTripsProvider.future);
      await viagens().cancel('v1');
      await container.read(upcomingTripsProvider.future);
      expect(firestore.leiturasProximasViagens, 2);
    });
  });

  test('nenhum comando volta a ser FutureProvider.family<void, ...>', () {
    // Um FutureProvider.family guarda o resultado por parâmetro: repetir a
    // chamada com os mesmos dados não executa de novo.
    final achados = <String>[];
    for (final f in Directory('lib/presentation/providers').listSync()) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final texto = f.readAsStringSync();
      if (RegExp(r'FutureProvider(\.autoDispose)?\.family<\s*void\b')
          .hasMatch(texto)) {
        achados.add(f.path.replaceAll('\\', '/'));
      }
    }
    expect(achados, isEmpty, reason: achados.join('\n'));
  });
}
