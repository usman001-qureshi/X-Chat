import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/paddings_and_margins.dart';
import '../../widgets/button_animation.dart';
import 'bottom_navigationbar_vm.dart';

class MyBottomNavigationBar extends HookConsumerWidget {
  const MyBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(bottomNavigationBarVm).selectedIndex;
    final screens = ref.watch(bottomNavigationBarVm).screens;


    return Scaffold(
      bottomNavigationBar: Container(
          padding: AppPaddings.mainBodyPadding,
          height: 72,
          width: double.infinity,
          decoration: BoxDecoration(color: AppColors.textFiledBg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ButtonAnimationWidget(
                // splashColor: Colors.transparent,
                // highlightColor: Colors.transparent,
                onTap: () {
                  ref.read(bottomNavigationBarVm).changeSelectedScreen(0);
                  ref.read(bottomNavigationBarVm).pageController.jumpToPage(0);

                },
                child: Container(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: BottomNavigationBarItem(
                        icon: selectedIndex == 0
                            ? AppImages.filledChatIcon
                            : AppImages.chatIcon,
                        isSelected: selectedIndex == 0),
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              ButtonAnimationWidget(
                // splashColor: Colors.transparent,
                // highlightColor: Colors.transparent,
                onTap: () {
                  ref.read(bottomNavigationBarVm).changeSelectedScreen(1);
                  ref.read(bottomNavigationBarVm).pageController.jumpToPage(1);

                },
                child: Container(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: BottomNavigationBarItem(
                        icon: selectedIndex == 1
                            ? AppImages.settings
                            : AppImages.settings,
                        isSelected: selectedIndex == 1),
                  ),
                ),
              ),
            ],
          )),
      body: Stack(
        children: [
          PageView(
            controller: ref.read(bottomNavigationBarVm).pageController,
            onPageChanged: (index) {
              ref.read(bottomNavigationBarVm).changeSelectedScreen(index);
              ref.read(bottomNavigationBarVm).pageController.jumpToPage(index);
            },
            children: screens,
          ),
        ],
      ),
    );
  }
}

class BottomNavigationBarItem extends HookConsumerWidget {
  final String icon;
  final bool isSelected;

  const BottomNavigationBarItem(
      {super.key, required this.icon, required this.isSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          icon,
          color: isSelected
              ?  AppColors.purple
              : AppColors.unSelectedItem,
        ),
        const SizedBox(
          height: 4,
        ),
        CircleAvatar(
          radius: 3,
          backgroundColor: isSelected
              ? AppColors.purple
              : AppColors.textFiledBg,
        ),
      ],
    );
  }
}
