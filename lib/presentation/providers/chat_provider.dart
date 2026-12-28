import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amazon_track_data/data/models/chat_message.dart';
import 'package:amazon_track_data/data/models/chat_conversation.dart';
import 'package:amazon_track_data/presentation/providers/service_provider.dart';
import 'package:amazon_track_data/presentation/providers/auth_provider.dart';

/// Stream de mensagens de um chat identificado por [chatId].
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, chatId) {
  final ds = ref.watch(firestoreDatasourceProvider);
  return ds.watchChatMessages(chatId);
});

/// Comandos do chat. Método em vez de FutureProvider.family: o provider
/// guardava o resultado por parâmetro, e o mesmo texto na mesma conversa não
/// era enviado de novo (nem reenviado depois de uma falha).
class ChatController {
  ChatController(this._ref);
  final Ref _ref;

  Future<void> send({
    required String chatId,
    required String text,
    required String senderName,
  }) async {
    final ds = _ref.read(firestoreDatasourceProvider);
    final uid = _ref.read(currentUserIdProvider);
    if (uid == null) throw Exception('Usuário não autenticado');

    final now = DateTime.now().millisecondsSinceEpoch;
    final msg = ChatMessage(
      id: '${uid}_$now',
      chatId: chatId,
      senderId: uid,
      senderName: senderName,
      text: text.trim(),
      timestamp: now,
    );
    await ds.sendChatMessage(msg);
  }
}

final chatControllerProvider = Provider<ChatController>(ChatController.new);

/// Stream da caixa de entrada do barqueiro — todas as conversas em que ele é participante.
final barqueiroChatInboxProvider =
    StreamProvider<List<ChatConversation>>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  if (uid == null) return const Stream.empty();
  final ds = ref.watch(firestoreDatasourceProvider);
  return ds.watchBarqueiroChatInbox(uid);
});
