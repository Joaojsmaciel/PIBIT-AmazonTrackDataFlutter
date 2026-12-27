import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amazon_track_data/data/models/user_model.dart';
import 'package:amazon_track_data/data/repositories/auth_repository.dart';

import 'location_provider.dart';
import 'service_provider.dart';

final authStateProvider = StreamProvider<bool>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
});

/// uid emitido pelo Firebase Auth a cada login, logout ou troca de conta.
final authUidProvider = StreamProvider<String?>((ref) {
  return ref.watch(authRepositoryProvider).authUidChanges;
});

/// uid do usuário logado. Recalculado a cada evento de autenticação, para
/// que tudo o que depende dele (barcos, conversas, histórico) acompanhe a
/// conta atual em vez de guardar a da primeira leitura.
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authUidProvider);
  return ref.watch(authRepositoryProvider).getCurrentUserId();
});

final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  ref.watch(currentUserIdProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  return await authRepo.getCurrentUser();
});

// Cache em memória do usuário logado.
// Populado após login bem-sucedido e ao carregar a MapScreen.
// Não depende do Firestore estar disponível. É descartado quando o uid da
// sessão deixa de ser o do usuário em cache (logout ou outra conta).
final userSessionProvider = StateProvider<UserModel?>((ref) {
  ref.listen<String?>(currentUserIdProvider, (_, uid) {
    final emCache = ref.controller.state;
    if (emCache != null && emCache.uid != uid) ref.controller.state = null;
  });
  return null;
});

/// Comandos de autenticação. Cada chamada executa de novo; os antigos
/// FutureProvider guardavam o resultado e um segundo logout na mesma sessão
/// não chegava ao Firebase.
class AuthController {
  AuthController(this._ref);

  final Ref _ref;

  AuthRepository get _repo => _ref.read(authRepositoryProvider);

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _repo.signIn(email: email, password: password);
    _ref.read(userSessionProvider.notifier).state = user;
    return user;
  }

  Future<UserModel?> signInWithGoogle({
    UserType userType = UserType.passageiro,
  }) async {
    final user = await _repo.signInWithGoogle(userType: userType);
    _ref.read(userSessionProvider.notifier).state = user;
    return user;
  }

  /// Encerra a viagem em andamento antes de sair: o serviço em segundo plano
  /// continuaria gravando com a conta anterior. Uma falha ao parar a viagem
  /// (por exemplo, de um plugin) é registrada e não impede o logout.
  Future<void> signOut() async {
    try {
      await _ref.read(logoutTrackingStopperProvider)();
    } catch (e) {
      debugPrint('[auth] falha ao encerrar a viagem no logout: $e');
    }
    await _repo.signOut();
    _ref.read(userSessionProvider.notifier).state = null;
    _ref.invalidate(currentUserProvider);
  }
}

final authControllerProvider = Provider<AuthController>(AuthController.new);
