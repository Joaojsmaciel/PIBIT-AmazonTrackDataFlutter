import 'package:flutter/foundation.dart';
import 'package:amazon_track_data/core/errors/failures.dart';
import 'package:amazon_track_data/data/datasources/firebase_auth_datasource.dart';
import 'package:amazon_track_data/data/datasources/firestore_datasource.dart';
import 'package:amazon_track_data/data/models/user_model.dart';

class AuthRepository {
  final FirebaseAuthDatasource _authDatasource;
  final FirestoreDatasource _firestoreDatasource;

  AuthRepository({
    required FirebaseAuthDatasource authDatasource,
    required FirestoreDatasource firestoreDatasource,
  })  : _authDatasource = authDatasource,
        _firestoreDatasource = firestoreDatasource;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String cpf,
    required UserType userType,
  }) async {
    final userCredential = await _authDatasource.signUpWithEmail(
      email: email,
      password: password,
    );

    final user = UserModel(
      uid: userCredential.user!.uid,
      email: email,
      fullName: fullName,
      cpf: cpf,
      userType: userType,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    // Nenhum dado pessoal (perfil, CPF, e-mail) é registrado em log (RNF-SEG-03).
    if (kDebugMode) debugPrint('[signUp] Credencial criada; gravando perfil.');

    // Retry com backoff progressivo — o Firestore pode estar transitoriamente
    // indisponível logo após a criação do usuário no Firebase Auth.
    Object? lastError;
    for (int attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        if (kDebugMode) debugPrint('[signUp] Tentativa ${attempt + 1}/3.');
        await Future.delayed(Duration(seconds: attempt));
      }
      try {
        await _firestoreDatasource.createUserWithUniqueCpf(user);
        return;
      } on ValidationFailure {
        // CPF já usado por outra conta (UC-01): não adianta repetir. Remove a
        // credencial recém-criada para que o e-mail possa ser reutilizado.
        await _descartarCredencialCriada();
        rethrow;
      } catch (e) {
        lastError = e;
      }
    }
    if (kDebugMode) debugPrint('[signUp] Falha ao gravar perfil após 3 tentativas.');
    throw lastError!;
  }

  Future<void> _descartarCredencialCriada() async {
    try {
      await _authDatasource.deleteCurrentUser();
    } catch (_) {
      // Se a remoção falhar, ao menos encerra a sessão da conta incompleta.
    }
    await _authDatasource.signOut();
  }

  /// Contas desativadas (`isActive == false`) não iniciam sessão (RN-14):
  /// encerra a sessão aberta pelo Firebase Auth e informa o motivo.
  Future<UserModel> _exigirContaAtiva(UserModel user) async {
    if (user.isActive) return user;
    await _authDatasource.signOut();
    throw FirebaseAuthFailure(
      message: 'Esta conta está desativada.',
      code: 'user-disabled',
    );
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _authDatasource.signInWithEmail(
        email: email,
        password: password,
      );
      // Usa o mesmo retry robusto de getCurrentUser
      return await getCurrentUser();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _authDatasource.signOut();
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _authDatasource.currentUser;
    if (firebaseUser == null) return null;

    // Tenta até 4 vezes com backoff progressivo (0s, 1s, 2s, 3s).
    // Necessário porque logo após o cadastro o documento pode ainda não ter
    // propagado no Firestore (race condition).
    Object? lastError;
    for (int attempt = 0; attempt < 4; attempt++) {
      if (attempt > 0) await Future.delayed(Duration(seconds: attempt));
      UserModel? user;
      try {
        user = await _firestoreDatasource.getUser(firebaseUser.uid);
      } catch (e) {
        lastError = e;
        continue; // Erro transitório — tenta novamente
      }
      if (user != null) return _exigirContaAtiva(user);
      // Documento não encontrado — aguarda próxima tentativa
    }

    if (lastError != null) throw lastError;
    return null;
  }

  Stream<bool> get authStateChanges {
    return _authDatasource.authStateChanges.map((user) => user != null);
  }

  /// uid da sessão, emitido a cada login, logout ou troca de conta.
  Stream<String?> get authUidChanges {
    return _authDatasource.authStateChanges.map((user) => user?.uid);
  }

  String? getCurrentUserId() {
    return _authDatasource.getCurrentUserId();
  }

  Future<UserModel?> signInWithGoogle({UserType userType = UserType.passageiro}) async {
    try {
      final userCredential = await _authDatasource.signInWithGoogle();
      final uid = userCredential.user!.uid;

      UserModel? user = await _firestoreDatasource.getUser(uid);
      if (user == null) {
        final firebaseUser = userCredential.user!;
        final newUser = UserModel(
          uid: uid,
          email: firebaseUser.email ?? '',
          fullName: firebaseUser.displayName ?? '',
          cpf: '',
          userType: userType,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        );
        await _firestoreDatasource.createUser(newUser);
        user = newUser;
      }
      return await _exigirContaAtiva(user);
    } catch (e) {
      rethrow;
    }
  }
}
