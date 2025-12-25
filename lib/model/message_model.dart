class MessageModel {
  String myId;
  String receiverId;
  String receiverName;
  String receiverImage;
  String message;
  String senderId;
  String type;
  String url;
  String thumbnail;
  int time;

  MessageModel({
    required this.receiverName,
    required this.receiverImage,
    required this.receiverId,
    required this.message,
    required this.senderId,
    required this.time,
    required this.myId,
    required this.thumbnail,
    required this.type,
    required this.url,
  });

  Map<String, dynamic> toJson() => {
    "my_id": myId,
    "receiver_id": receiverId,
    "receiver_image": receiverImage,
    "receiver_name": receiverName,
    "sender_id": senderId,
    "message": message,
    "time": time,

  };

  factory MessageModel.fromJson(Map<dynamic, dynamic> json) {
    var model = MessageModel(
        thumbnail: json["thumbnail"]??"",
        url: json["url"]??"",
        type: json["type"]??"",
        myId: json["my_id"] ?? "",
        receiverId: json["receiver_id"] ?? "",
        receiverImage: json["receiver_image"] ?? "",
        receiverName: json["receiver_name"] ?? "",
        senderId: json["sender_id"] ?? "",
        message: json["message"] ?? "",
        time: json["time"] ?? 0);
    return model;
  }
}
