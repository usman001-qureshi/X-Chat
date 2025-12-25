import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../model/user_model.dart';
import '../../view/constants/app_colors.dart';
import '../helpers/vm/view_model.dart';


final userServicesProvider = ChangeNotifierProvider<UserServices>((ref) {
  return UserServices();
});

class UserServices extends ViewModel {
  final supabase = Supabase.instance.client;
  UserServices();
  Future<UserModel> getUserInfo(String userId) async {
    final response =
    await supabase.from("usersData").select().eq("user_id", userId);
    final data = response as List<dynamic>;
    UserModel userModel = UserModel.fromJson(data.first);
    return userModel;
  }

  Future<void> updateUsersData(String name, File? image) async {
    showLoading();

    if (image != null) {
      print("called");
      String? imageUrl = await uploadProfileImageToSupabaseAndGetUrl(
          image, supabase.auth.currentUser!.id);
      await supabase.from("usersData").update({
        "image": imageUrl,
      }).eq("user_id", supabase.auth.currentUser!.id);
    }
    if (name.isNotEmpty) {
      await supabase.from("usersData").update({
       "name":name
      }).eq("user_id", supabase.auth.currentUser!.id);
      Fluttertoast.showToast(msg: "Profile updated successfully");
      hideLoading();
    } else {
      hideLoading();
      Fluttertoast.showToast(msg: "Please enter all the fields");
    }
  }

  Future<String?> uploadProfileImageToSupabaseAndGetUrl(
      File file, String userId) async {
    try {
      String fileName = "profile_image.jpg";
      final imagePath =
          "/$userId/$fileName";
      await Supabase.instance.client.storage.from("pictures").upload(
          imagePath, file,
          fileOptions: const FileOptions(upsert: true));
      final imageUrl = Supabase.instance.client.storage
          .from('pictures')
          .getPublicUrl(imagePath);

      if (imageUrl.isNotEmpty) {
        return imageUrl;
      }
    } catch (e) {
      print("error $e");
      hideLoading();
      Fluttertoast.showToast(
          msg: "Exception caught ${e.toString()}",
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black);
      if (kDebugMode) {
        print('Exception caught: $e');
      }
      return null;
    }
    return null;
  }





  Future<void> deletePost(int postId) async {
    try {
      await supabase.from("profilePosts").delete().eq("id", postId);
    } catch (e) {
      if (kDebugMode) {
        print("error ${e.toString()}");
      }
    }
  }





  Future<List<UserModel>> getAllUsers() async {
    final response = await supabase
        .from("usersData")
        .select()
        .neq("user_id", Supabase.instance.client.auth.currentUser!.id);
    final data = response as List<dynamic>;
    List<UserModel> users = [];
    for (var value in data) {
      UserModel userModel = UserModel.fromJson(value);
      if(userModel.userId!=supabase.auth.currentUser!.id){
        users.add(userModel);
      }
    }
    users.sort((a,b)=>a.name.compareTo(b.name));
    return users;
  }

  Future<List<UserModel>> getAllUsersList() async {
    final response = await supabase.from("usersData").select();
    final data = response as List<dynamic>;
    List<UserModel> users = [];
    for (var value in data) {
      UserModel userModel = UserModel.fromJson(value);
      users.add(userModel);
    }
    return users;
  }

  Future<void> addLike({
    required String otherId,
    required String name,
    required String email,
    required String image,
  }) async {
    await supabase.from("likes").insert({
      "likedOn": otherId,
      "user_id": supabase.auth.currentUser!.id,
      "name": name,
      "email": email,
      "image": image,
    });
    Fluttertoast.showToast(msg: "Like added");
  }

  Future<void> removeLIke({
    required String otherId,
  }) async {
    await supabase
        .from("likes")
        .delete()
        .eq(
      "likedOn",
      otherId,
    )
        .eq("user_id", supabase.auth.currentUser!.id);
    Fluttertoast.showToast(msg: "Like removed");
  }

  Future<void> launchDialer(String number) async {
    final Uri url = Uri.parse("tel:$number");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (kDebugMode) {
        print("Could not launch dialer");
      }
    }
  }

  Future<void> launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: '', // You can add subject/body like: 'subject=Hello&body=Message'
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      if (kDebugMode) {
        print("Could not launch email app");
      }
    }
  }





  Future<void> toggleOnlineStatus(bool status) async {
    if (supabase.auth.currentSession != null) {
      final userId = supabase.auth.currentUser!.id;
      try {
        await supabase.from("active_status").upsert(
          {
            "user_id": userId,
            "is_active": status,
            "last_seen": DateTime.now().millisecondsSinceEpoch,
          },
          onConflict: 'user_id',
        );
      } catch (e) {
        print("error $e");
      }
    }
  }

  Stream<bool> checkOnlineStatus(String userId) {
    return Supabase.instance.client
        .from('active_status')
        .stream(primaryKey: ['user_id']) //
        .eq('user_id', userId)
        .map((data) {
      if (data.isEmpty) return false; // no record = offline
      final row = data.first;
      return row['is_active'] == true; // explicitly check for true
    });
  }

  Future<File?> compressImage(File file) async {
    final targetPath =
        "${file.parent.path}/${DateTime.now().millisecondsSinceEpoch}.jpg";
    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 70, // you can tweak this
    );
    return File(result!.path);
  }



  Future<void> blockUser(String userId) async {
    List<String> blockedUsers = [];
    final response = await supabase
        .from("usersData")
        .select()
        .eq("user_id", supabase.auth.currentUser!.id);
    final data = response as List<dynamic>;
    for (var value in data) {
      UserModel model = UserModel.fromJson(value);
      blockedUsers.addAll(model.blockedUsers);
    }

    blockedUsers.add(userId);
    await supabase.from("usersData").update({"blocked_ids": blockedUsers}).eq(
        "user_id", supabase.auth.currentUser!.id);
    Fluttertoast.showToast(
        msg: "User blocked",
        gravity: ToastGravity.TOP,
        backgroundColor: AppColors.textFiledBg,
        textColor: Colors.white);
  }

  Future<void> unblockUser(String userId) async {
    List<String> blockedUsers = [];
    final response = await supabase
        .from("usersData")
        .select()
        .eq("user_id", supabase.auth.currentUser!.id);
    final data = response as List<dynamic>;
    for (var value in data) {
      UserModel model = UserModel.fromJson(value);
      blockedUsers.addAll(model.blockedUsers.where((e) => e != userId));
    }
    blockedUsers.remove(userId);
    await supabase.from("usersData").update({"blocked_ids": blockedUsers}).eq(
        "user_id", supabase.auth.currentUser!.id);
    Fluttertoast.showToast(
        msg: "User unblocked",
        gravity: ToastGravity.TOP,
        backgroundColor: AppColors.textFiledBg,
        textColor: Colors.white);
  }
}
