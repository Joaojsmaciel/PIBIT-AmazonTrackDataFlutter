import 'package:flutter/foundation.dart';

/// Desliga `debugPrint` em builds release (RNF-SEG-03): `debugPrint` também
/// imprime no logcat em release, e mensagens de erro podem carregar dados
/// de Firestore ou do dispositivo. Deve ser chamado no início de cada isolate
/// (app principal e serviço de rastreamento em background).
void silenciarLogsEmRelease() {
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }
}
