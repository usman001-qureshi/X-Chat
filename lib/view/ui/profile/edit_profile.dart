import 'package:chat_app/view/ui/profile/setting_vm.dart';
import 'package:chat_app/view/widgets/primary_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../controller/providers/user_provider.dart';

import '../../../controller/services/user_services.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/paddings_and_margins.dart';
import '../../widgets/custom_textfields.dart';

import '../../widgets/image_box.dart';
import '../auth/auth_vm.dart';


class EditProfile extends HookConsumerWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersData = ref
        .watch(userInfoProvider(Supabase.instance.client.auth.currentUser!.id));
    final nameController = useTextEditingController();
    final imageFile = ref.watch(settingVmProvider).imageFile;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity != null && details.primaryVelocity! > 250) {
          // Swipe from left to right
          if (Navigator.of(context).canPop()) {
            ref.refresh(userInfoProvider(
                Supabase.instance.client.auth.currentUser!.id));
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
          appBar: AppBar(
            scrolledUnderElevation: 0,
            backgroundColor: AppColors.blackBg,
            leadingWidth: 0,
            centerTitle: false,
            leading: const Text(""),
            title: InkWell(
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
                    width: 5,
                  ),
                  Text(
                    "Edit Profile",
                    style: GoogleFonts.poppins(
                        color: AppColors.offWhite,
                        fontWeight: FontWeight.w500,
                        fontSize: 19),
                  )
                ],
              ),
            ),
            // toolbarHeight: 10,
            systemOverlayStyle: SystemUiOverlayStyle(
                statusBarBrightness: Brightness.dark,
                statusBarColor: AppColors.blackBg),
          ),
          body: usersData.when(data: (usersInfo) {
            if (nameController.text.isEmpty) {
              nameController.text = usersInfo.name;
            }

            return Padding(
              padding: AppPaddings.mainBodyPadding,
              child: SafeArea(
                child: SingleChildScrollView(
                  child: StatefulBuilder(builder: (context, setState) {


                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(
                          height: 10,
                        ),
                        Center(
                          child: InkWell(
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                            onTap: () {
                              ref.read(settingVmProvider).showImagePickerBottomSheet(context);
                            },
                            child: Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  height: 110,
                                  width: 110,
                                  decoration: BoxDecoration(
                                    // color: AppColors.red,
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Container(
                                    height: 105,
                                    width: 105,
                                    decoration: BoxDecoration(
                                        color: AppColors.textFiledBg,
                                        borderRadius:
                                        BorderRadius.circular(10)),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: imageFile != null
                                          ? Image.file(
                                        imageFile,
                                        height: 105,
                                        width: 105,
                                        fit: BoxFit.cover,
                                      )
                                          : usersInfo.image.isEmpty
                                          ? Icon(
                                        Icons.person,
                                        color: AppColors.offWhite,
                                        size: 80,
                                      )
                                          : ImageBox(
                                          boxFit: BoxFit.cover,
                                          imageUrl: usersInfo.image,
                                          height: 105,
                                          width: 105),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundColor:  AppColors.purple,
                                    child: Center(
                                        child:
                                        SvgPicture.asset(AppImages.camera)),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        RegistrationTextFields(
                            hintText: "Enter first name",
                            controller: nameController,
                            label: "First Name",
                            textType: TextInputType.name,
                            capitalization: TextCapitalization.words),
                        const SizedBox(
                          height: 15,
                        ),
                        const SizedBox(
                          height: 30,
                        ),
                        MyCustomColorButton(onTap: () async {
                          if (usersInfo.name == nameController.text&&
                              imageFile == null) {
                            Fluttertoast.showToast(
                                msg:
                                "Please change something to update your information");
                          } else {
                            await ref
                                .read(userServicesProvider)
                                .updateUsersData(
                                nameController.text,
                                imageFile);
                            ref.refresh(userInfoProvider(Supabase
                                .instance.client.auth.currentUser!.id));
                          }
                        }, title: "Save Changes", loading: ref.watch(userServicesProvider).loading, isEnabled: true),
                        const SizedBox(
                          height: 10,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            );
          }, error: (error, stacktrace) {
            return Center(child: Text("error ${error.toString()}"));
          }, loading: () {
            return Center(
                child: LoadingAnimationWidget.progressiveDots(
                    color: Colors.white, size: 30));
          })),
    );
  }
}
