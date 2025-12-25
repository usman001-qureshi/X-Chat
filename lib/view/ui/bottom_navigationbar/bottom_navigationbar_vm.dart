import 'package:chat_app/view/ui/chats/chat_screen.dart';
import 'package:chat_app/view/ui/profile/edit_profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/legacy.dart';

import '../../../controller/helpers/vm/view_model.dart';

import '../../constants/app_colors.dart';
import '../profile/setting_screen.dart';

final bottomNavigationBarVm = ChangeNotifierProvider<BottomNavigationVm>((ref) {
  return BottomNavigationVm();
});

class BottomNavigationVm extends ViewModel {
  BottomNavigationVm();

  final PageController pageController = PageController();
  int selectedIndex = 0;
  List<Widget> screens = [
    ChatScreen(),
    SettingScreen(),

  ];

  void changeSelectedScreen(int index) {
    selectedIndex = index;
    notifyListeners();
  }

  void resetStatusBarStyle() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarIconBrightness: Brightness.light,
        statusBarColor: AppColors.blackBg));
  }
}
