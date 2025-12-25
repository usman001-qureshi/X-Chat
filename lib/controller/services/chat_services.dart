import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../model/chat_model.dart';
import '../../model/message_model.dart';
import '../helpers/vm/view_model.dart';

final chatServiceProvider = ChangeNotifierProvider<ChatServices>((ref) {
  return ChatServices();
});

class ChatServices extends ViewModel {
  final supabase = Supabase.instance.client;

  ChatServices();

  Future<void> sendOneToOneMessage({
    required String receiverId,
    required String receiverName,
    required String receiverImage,
    required String message,
    required String myName,
    required String myImage,
    String? messageType,
    String? url,
    String? thumbnail,
  }) async {
    try {
      /// first we will add message in current user row from where current user  will get chats
      await supabase.from("chats").upsert({
        "last_msg": message.isEmpty && messageType != null
            ? messageType
            : message,
        "time": DateTime.now().millisecondsSinceEpoch,
        "name": receiverName,
        "image": receiverImage,
        "sender_name": myName,
        "user_id": receiverId,
        "sender_id": supabase.auth.currentUser!.id,
        "my_id": supabase.auth.currentUser!.id,
        "unread_msgs": 0,
      }, onConflict: 'my_id,user_id');

      /// msg added in chat table now we will add the message in message table as well
      await supabase.from("messages").insert({
        "my_id": supabase.auth.currentUser!.id,
        "receiver_id": receiverId,
        "receiver_name": receiverName,
        "message": message,
        "time": DateTime.now().millisecondsSinceEpoch,
        "sender_id": supabase.auth.currentUser!.id,
        "receiver_image": receiverImage,
      });

      ///  msg is added on current user side now we have to add it on receiver side two
      /// here we are adding message in chats table for receiver side
      /// first fetch unread msgs from receiver side
      final response = await supabase
          .from("chats")
          .select()
          .eq("my_id", receiverId)
          .eq("user_id", supabase.auth.currentUser!.id);
      final data = response as List<dynamic>;
      int count = 0;
      if (data.isNotEmpty) {
        count = data.first["unread_msgs"] as int;
      }

      /// now we will update the count in chats table for receiver side
      await supabase.from("chats").upsert({
        "last_msg": message.isEmpty && messageType != null
            ? messageType
            : message,
        "time": DateTime.now().millisecondsSinceEpoch,
        "name": myName,
        "image": myImage,
        "sender_name": myName,
        "user_id": supabase.auth.currentUser!.id,
        "sender_id": supabase.auth.currentUser!.id,
        "my_id": receiverId,
        "unread_msgs": count + 1,
      }, onConflict: 'my_id,user_id');

      ///  msg is  added in chat table now we will add the message in message table for receiver side  as well
      await supabase.from("messages").insert({
        "my_id": receiverId,
        "receiver_id": supabase.auth.currentUser!.id,
        "receiver_name": myName,
        "message": message,
        "time": DateTime.now().millisecondsSinceEpoch,
        "sender_id": supabase.auth.currentUser!.id,
        "receiver_image": myImage,
        if (messageType != null) "type": messageType,
        if (url != null) "url": url,
        if (thumbnail != null) "thumbnail": thumbnail,
      });

      /// in first two functions we are adding msg in chat table and msg table for current user side
      /// and in last two functions we are adding message in chat table and msg table for receiver side
    } catch (e) {
      if (kDebugMode) {
        print("error ${e.toString()}");
      }
    } finally {}
  }

  Stream<List<ChatsModel>> fetchChatListStream() {
    final currentUserId = Supabase.instance.client.auth.currentUser!.id;

    return Supabase.instance.client
        .from("chats")
        .stream(primaryKey: ["id"])
        .map((data) {
          List<ChatsModel> chats = [];

          for (var value in data) {
            final isMyId = value['my_id'] == currentUserId;
            final members = List<String>.from(value['members'] ?? []);
            final isInMembers = members.contains(currentUserId);

            if (isMyId || isInMembers) {
              ChatsModel model = ChatsModel.fromJson(value);
              chats.add(model);
            }
          }

          chats.sort((a, b) => b.time.compareTo(a.time));
          return chats;
        });
  }

  Stream<List<MessageModel>> fetchMessageStream(String receiverId) {
    final myId = supabase.auth.currentUser!.id;
    return Supabase.instance.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('my_id', myId) // only one .eq allowed
        .map((data) {
          final filtered = data
              .where((item) => item['receiver_id'] == receiverId)
              .map((item) => MessageModel.fromJson(item))
              .toList();
          filtered.sort((a, b) => a.time.compareTo(b.time));
          return filtered;
        });
  }

  Future<void> markAsRead(String receiverId) async {
    await supabase
        .from("chats")
        .update({"unread_msgs": 0})
        .eq("my_id", supabase.auth.currentUser!.id)
        .eq("user_id", receiverId);
  }

  Future<void> deleteChat(int chatId) async {
    await supabase.from("chats").delete().eq("id", chatId);
    await supabase.from("group_messages").delete().eq("group_id", chatId);
    Fluttertoast.showToast(msg: "Chat deleted");
  }
}
