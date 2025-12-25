class UserModel {
  String userId;
  String name;
  String email;
  String image;
  int id;
  List<String> blockedUsers;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.image,
    required this.id,
    required this.blockedUsers,
  });

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "name": name,
    "email": email,
    "image": image,
    "id": id,
    "blocked_ids": blockedUsers,
  };

  factory UserModel.fromJson(Map<dynamic, dynamic> json) {
    var model = UserModel(
      blockedUsers: json["blocked_ids"] != null
          ? List<String>.from(json["blocked_ids"])
          : <String>[],
      id: json["id"] ?? 0,
      name: json["name"] ?? "",
      email: json["email"] ?? "",
      image: json["image"] ?? "",
      userId: json["user_id"] ?? "",
    );
    return model;
  }
}
