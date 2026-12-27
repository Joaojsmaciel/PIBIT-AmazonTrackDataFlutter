// Troca de conta na mesma sessão do app: login, logout e o estado que depende
// do usuário (uid, cache da sessão e viagem em andamento), com Firebase Auth e
// Firestore em memória.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:amazon_track_data/data/models/user_model.dart';
import 'package:amazon_track_data/data/repositories/auth_repository.dart';
import 'package:amazon_track_data/presentation/providers/auth_provider.dart';
import 'package:amazon_track_data/presentation/providers/geofence_provider.dart';
import 'package:amazon_track_data/presentation/providers/location_provider.dart';
import 'package:amazon_track_data/presentation/providers/service_provider.dart';

import '../helpers/fakes.dart';

const _senha = 'senha123';
const _emailA = 'barqueiro.a@teste.example';
const _emailB = 'passageira.b@teste.example';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthDatasource auth;
  late AuthRepository repo;
  late ProviderContainer container;
  late List<String?> paradasDeViagem;
  late String uidA;
  late String uidB;

  // Deixa o stream do Firebase Auth (em memória) entregar os eventos.
  Future<void> eventos() => Future<void>.delayed(Duration.zero);

  AuthController controller() => container.read(authControllerProvider);

  setUp(() async {
    auth = FakeAuthDatasource();
    repo = AuthRepository(
      authDatasource: auth,
      firestoreDatasource: FakeFirestoreDatasource(),
    );

    await repo.signUp(
      email: _emailA,
      password: _senha,
      fullName: 'Barqueiro A',
      cpf: '52998224725',
      userType: UserType.barqueiro,
    );
    uidA = repo.getCurrentUserId()!;
    await repo.signOut();
    await repo.signUp(
      email: _emailB,
      password: _senha,
      fullName: 'Passageira B',
      cpf: '11144477735',
      userType: UserType.passageiro,
    );
    uidB = repo.getCurrentUserId()!;
    await repo.signOut();

    // Registra o uid ainda logado em cada encerramento de viagem pedido pelo
    // logout (o ForegroundService não existe no host).
    paradasDeViagem = [];
    container = ProviderContainer(overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      logoutTrackingStopperProvider.overrideWithValue(
        () async => paradasDeViagem.add(repo.getCurrentUserId()),
      ),
    ]);
    addTearDown(container.dispose);
    container.listen(currentUserIdProvider, (_, __) {});
    container.listen(userSessionProvider, (_, __) {});
    await eventos();
  });

  test('uid acompanha login, logout e troca de conta', () async {
    expect(container.read(currentUserIdProvider), isNull);

    await controller().signIn(email: _emailA, password: _senha);
    await eventos();
    expect(container.read(currentUserIdProvider), uidA);

    await controller().signOut();
    await eventos();
    expect(container.read(currentUserIdProvider), isNull);

    await controller().signIn(email: _emailB, password: _senha);
    await eventos();
    expect(container.read(currentUserIdProvider), uidB);
  });

  test('login e logout repetidos na mesma sessão chegam ao Firebase', () async {
    for (var i = 0; i < 2; i++) {
      await controller().signIn(email: _emailA, password: _senha);
      expect(repo.getCurrentUserId(), uidA, reason: 'login ${i + 1}');
      await controller().signOut();
      expect(repo.getCurrentUserId(), isNull, reason: 'logout ${i + 1}');
    }
  });

  test('logout encerra a viagem em andamento antes de sair da conta',
      () async {
    await controller().signIn(email: _emailA, password: _senha);
    await controller().signOut();
    await controller().signIn(email: _emailB, password: _senha);
    await controller().signOut();

    expect(paradasDeViagem, [uidA, uidB]);
  });

  test('login guarda o usuário da conta atual em cache e o logout o descarta',
      () async {
    await controller().signIn(email: _emailA, password: _senha);
    await eventos();
    expect(container.read(userSessionProvider)?.uid, uidA);

    await controller().signOut();
    await eventos();
    expect(container.read(userSessionProvider), isNull);
  });

  test('cache da conta anterior é descartado quando outra conta entra',
      () async {
    await controller().signIn(email: _emailA, password: _senha);
    await eventos();

    // Outra conta entra sem passar pelo logout do app.
    await auth.signInWithEmail(email: _emailB, password: _senha);
    await eventos();

    expect(container.read(currentUserIdProvider), uidB);
    expect(container.read(userSessionProvider), isNull);
  });

  test('barco acompanhado salvo é o da conta atual', () async {
    SharedPreferences.setMockInitialValues({
      'watched_boat_id_$uidA': 'barco-de-a',
      'watched_boat_id_$uidB': 'barco-de-b',
    });
    container.listen(watchedBoatIdProvider, (_, __) {});
    Future<void> restaurar() =>
        Future<void>.delayed(const Duration(milliseconds: 20));

    await controller().signIn(email: _emailA, password: _senha);
    await restaurar();
    expect(container.read(watchedBoatIdProvider), 'barco-de-a');

    await controller().signOut();
    await restaurar();
    expect(container.read(watchedBoatIdProvider), isNull);

    await controller().signIn(email: _emailB, password: _senha);
    await restaurar();
    expect(container.read(watchedBoatIdProvider), 'barco-de-b');
  });

  test('falha ao encerrar a viagem não impede o logout', () async {
    final comFalha = ProviderContainer(overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      logoutTrackingStopperProvider.overrideWithValue(
        () async => throw StateError('plugin indisponível'),
      ),
    ]);
    addTearDown(comFalha.dispose);
    final ctrl = comFalha.read(authControllerProvider);

    await ctrl.signIn(email: _emailA, password: _senha);
    await ctrl.signOut();

    expect(repo.getCurrentUserId(), isNull);
    expect(comFalha.read(userSessionProvider), isNull);
  });
}
