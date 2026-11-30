import 'package:amazon_track_data/core/errors/failures.dart';

/// Converte um erro em mensagem curta, em português, adequada para exibição
/// ao usuário (RI-01, RI-08, RNF-USA-03). Nunca expõe a estrutura interna
/// (`Failure(message: …, code: …)`) nem textos do SDK em inglês.
String mensagemAmigavel(Object erro) {
  if (erro is Failure) {
    final porCodigo = _mensagensPorCodigo[erro.code];
    if (porCodigo != null) return porCodigo;
    if (erro is ValidationFailure) return erro.message;
  }
  return 'Não foi possível concluir a operação. Tente novamente.';
}

const Map<String, String> _mensagensPorCodigo = {
  // Firebase Auth
  'invalid-credential': 'E-mail ou senha incorretos.',
  'wrong-password': 'E-mail ou senha incorretos.',
  'user-not-found': 'E-mail ou senha incorretos.',
  'invalid-email': 'E-mail inválido.',
  'email-already-in-use': 'Este e-mail já está cadastrado.',
  'weak-password': 'A senha é muito fraca. Use pelo menos 6 caracteres.',
  'too-many-requests':
      'Muitas tentativas seguidas. Aguarde alguns minutos e tente novamente.',
  'user-disabled': 'Esta conta está desativada.',
  'network-request-failed': 'Sem conexão. Verifique sua internet e tente novamente.',
  'channel-error': 'Falha de comunicação. Verifique sua conexão e tente novamente.',
  // Cadastro
  'cpf-already-in-use': 'Este CPF já está cadastrado em outra conta.',
  'google-sign-in-cancelled': 'Login com Google cancelado.',
  // Firestore / Storage
  'unavailable': 'Serviço indisponível no momento. Tente novamente.',
  'permission-denied': 'Você não tem permissão para realizar esta ação.',
};
