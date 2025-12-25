import 'package:hooks_riverpod/hooks_riverpod.dart';


import '../../model/chat_model.dart';
import '../../model/message_model.dart';
import '../services/chat_services.dart';
final chatsStreamProvider = StreamProvider<List<ChatsModel>>((ref) {
  final chatServices = ref.read(chatServiceProvider);
  return chatServices.fetchChatListStream();
});
final messageProvider =
StreamProvider.family<List<MessageModel>, String>((ref, id) {
  final chatServices = ref.read(chatServiceProvider);
  return chatServices.fetchMessageStream(id);
});
