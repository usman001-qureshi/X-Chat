class ChatsModel {
  int id;
  String name;
  String image;
  String type;
  String userId;
  String senderId;
  String myId;
  String lastMsg;
  int time;
  int unreadCount;
  String senderName;
  Map<String, int>? unreadCounts;
  List<String> members;
  String description;
  String creatorId;
  String messageType;

  ChatsModel({
    required this.id,
    required this.name,
    required this.image,
    required this.type,
    required this.userId,
    required this.senderId,
    required this.time,
    required this.unreadCount,
    required this.senderName,
    required this.myId,
    required this.lastMsg,
    required this.description,
    required this.members,
    required this.unreadCounts,
    required this.creatorId,
    required this.messageType,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "type": type,
    "user_id": userId,
    "image": image,
    "sender_id": senderId,
    "sender_name": senderName,
    "unread_msgs": unreadCount,
    "my_id": myId,
    "last_msg": lastMsg,
    "time": time,
    "unread_counts": unreadCounts,
    "description": description,
    "members": members,
    "id": id,
    "creator_id": creatorId,
    "message_type":messageType,
  };

  factory ChatsModel.fromJson(Map<dynamic, dynamic> json) {
    var model = ChatsModel(
        creatorId: json["creator_id"] ?? "",
        id: json["id"] ?? 0,
        description: json["description"] ?? "",
        unreadCounts: json["unread_counts"] != null
            ? Map<String, int>.from(json["unread_counts"])
            : null,
        members: json["members"] != null
            ? List<String>.from(json["members"])
            : <String>[],
        type: json["type"] ?? "",
        myId: json["my_id"] ?? "",
        userId: json["user_id"] ?? "",
        name: json["name"] ?? "",
        image: json["image"] ?? "",
        lastMsg: json["last_msg"] ?? "",
        unreadCount: json["unread_msgs"] ?? 0,
        time: json["time"] ?? 0,
        senderName: json["sender_name"] ?? "",
        senderId: json["sender_id"] ?? "",
        messageType: json["message_type"]??""
    );
    return model;
  }
}
