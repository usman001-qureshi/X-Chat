import 'package:chat_app/controller/services/user_services.dart';
import 'package:chat_app/model/user_model.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final userInfoProvider = FutureProvider.family<UserModel, String>((
  ref,
  userId,
) {
  final userServices = ref.read(userServicesProvider);
  return userServices.getUserInfo(userId);
});

final allUsersListProvider = FutureProvider<List<UserModel>>((ref) {
  final userServices = ref.read(userServicesProvider);
  return userServices.getAllUsersList();
});
