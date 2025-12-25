import 'package:chat_app/view/ui/profile/edit_profile.dart';
import 'package:chat_app/view/ui/profile/setting_vm.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../controller/providers/user_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/paddings_and_margins.dart';
import '../../widgets/setting_custom_widget.dart';



class SettingScreen extends HookConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userData = ref
        .watch(userInfoProvider(Supabase.instance.client.auth.currentUser!.id));
    useEffect(() {
      ref.refresh(
          userInfoProvider(Supabase.instance.client.auth.currentUser!.id));
      return null;
    }, []);
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! > 250) {
          // Swipe from left to right
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          scrolledUnderElevation: 0,
          leading: const Text(""),
          leadingWidth: 0,
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  Navigator.pop(context);
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.offWhite,
                    ),
                    const SizedBox(
                      width: 4,
                    ),
                    Text(
                      "Setting",
                      style: GoogleFonts.poppins(
                          color: AppColors.offWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
          centerTitle: false,
          systemOverlayStyle: SystemUiOverlayStyle(
              statusBarBrightness: Brightness.dark,
              statusBarColor: AppColors.textFiledBg),
          backgroundColor: AppColors.textFiledBg,
        ),
        body: SafeArea(
          child: Padding(
              padding: AppPaddings.mainBodyPadding,
              child: userData.when(data: (userInfo) {
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 20,
                      ),
                      Center(
                        child: Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5)),
                          child: userInfo.image.isNotEmpty
                              ? ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.network(
                                userInfo.image,
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                              ))
                              : ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Icon(
                                Icons.person,
                                color: AppColors.offWhite,
                                size: 70,
                              )),
                        ),
                      ),
                      const SizedBox(
                        height: 25,
                      ),
                      SettingCustomRow(
                          onTap: () {
                           Navigator.push(context, MaterialPageRoute(builder: (context)=>EditProfile()));
                          },
                          title: "Edit Profile",
                          icon: AppImages.userProfile),
                      SettingCustomRow(
                          onTap: () {
                            ref.read(settingVmProvider).showFeatureUnderDevelopmentToast();
                          },
                          title: "Privacy Policy",
                          icon: AppImages.privacyPolicy),
                      SettingCustomRow(
                          onTap: () {
                            ref.read(settingVmProvider).showFeatureUnderDevelopmentToast();
                          },
                          title: "Terms & Conditions",
                          icon: AppImages.termsAndCondition),
                      SettingCustomRow(
                          onTap: () {
                            ref.read(settingVmProvider).showFeatureUnderDevelopmentToast();
                          },
                          title: "FAQs",
                          icon: AppImages.faqs),

                      InkWell(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () {


                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(AppImages.logout),
                            const SizedBox(
                              width: 10,
                            ),
                            Text(
                              "Log Out",
                              style: GoogleFonts.poppins(
                                  color: AppColors.red,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500),
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }, error: (error, stacktrace) {
                return Text("error ${error}");
              }, loading: () {
                return Center(
                    child: LoadingAnimationWidget.progressiveDots(
                        color: Colors.white, size: 30));
              })),
        ),
      ),
    );
  }
}
