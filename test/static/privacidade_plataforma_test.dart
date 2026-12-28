// Inspeção estática de privacidade e plataforma: backup do Android, textos de
// permissão do iOS, dados pessoais em logs e a trilha da tela de detalhe.
//
// Executar a partir da raiz do projeto.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _ler(String caminho) => File(caminho).readAsStringSync();

void main() {
  test('Android não inclui os dados do app no backup do Google', () {
    final manifesto = _ler('android/app/src/main/AndroidManifest.xml');
    expect(manifesto, contains('android:allowBackup="false"'));
    expect(manifesto,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'));

    final regras =
        _ler('android/app/src/main/res/xml/data_extraction_rules.xml');
    for (final secao in ['cloud-backup', 'device-transfer']) {
      final bloco = RegExp('<$secao>(.*?)</$secao>', dotAll: true)
          .firstMatch(regras)
          ?.group(1);
      expect(bloco, isNotNull, reason: 'falta <$secao>');
      for (final dominio in ['database', 'sharedpref', 'file', 'root']) {
        expect(bloco, contains('<exclude domain="$dominio" />'),
            reason: '<$secao> não exclui $dominio');
      }
    }
  });

  test('iOS declara o texto de permissão para cada fonte de imagem usada', () {
    final plist = _ler('ios/Runner/Info.plist');
    final usos = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');

    if (usos.contains('ImageSource.gallery')) {
      expect(plist, contains('<key>NSPhotoLibraryUsageDescription</key>'));
    }
    if (usos.contains('ImageSource.camera')) {
      expect(plist, contains('<key>NSCameraUsageDescription</key>'));
    }
  });

  test('nenhum log registra nome, e-mail ou CPF do usuário', () {
    // Pega chamadas de log em várias linhas, até o fechamento ");".
    final chamada = RegExp(r'(debugPrint|print)\((.*?)\);', dotAll: true);
    final dadoPessoal = RegExp(
        r'\$\{?[\w.?!]*(fullName|userName|senderName|displayName|email|cpf)'
        r'|\$\{?(user|currentUser|session)(\}|\b)',
        caseSensitive: false);
    final achados = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final texto = f.readAsStringSync();
      for (final m in chamada.allMatches(texto)) {
        if (dadoPessoal.hasMatch(m.group(2)!)) {
          final linha = '\n'.allMatches(texto.substring(0, m.start)).length + 1;
          achados.add('${f.path.replaceAll('\\', '/')}:$linha');
        }
      }
    }
    expect(achados, isEmpty, reason: achados.join('\n'));
  });

  test('detalhe da viagem ao vivo mostra a trilha do próprio barco', () {
    final tela = _ler('lib/presentation/screens/trip_live_detail_screen.dart');
    expect(tela, contains('boatTrailProvider(widget.boatId)'));
    expect(tela, isNot(contains('watchedBoatTrailProvider')));
  });
}
