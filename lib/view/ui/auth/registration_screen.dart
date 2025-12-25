import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/paddings_and_margins.dart';
import '../../widgets/custom_textfields.dart';
import '../../widgets/fade_in_animation.dart';
import '../../widgets/primary_button.dart';
import 'auth_vm.dart';

class RegistrationScreen extends HookConsumerWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusNode1 = useFocusNode();
    final focusNode2 = useFocusNode();
    final focusNode3 = useFocusNode();
    final emailController = useTextEditingController();
    final nameController = useTextEditingController();
    final passwordController = useTextEditingController();

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Image.network(
              "https://wallpapers.com/images/thumbnail/emoticons-and-symbols-whatsapp-chat-81z2ulpylfyqalb3.jpg",
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(color: Colors.transparent),
            ),
            Container(color: AppColors.offWhite.withOpacity(0.005)),
            Center(
              child: Padding(
                padding: AppPaddings.mainBodyPadding,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 70),
                      FadeInAnimation(
                        milliSeconds: 300,
                        child: Center(
                          child: Text(
                            "X-Chat",
                            style: GoogleFonts.poppins(
                              color: AppColors.offWhite,
                              fontWeight: FontWeight.w500,
                              fontSize: 25,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 70),
                      FadeInAnimation(
                        milliSeconds: 350,
                        child: Text(
                          "Create your account",
                          style: GoogleFonts.poppins(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.offWhite,
                          ),
                        ),
                      ),
                      SizedBox(height: 15),
                      FadeInAnimation(
                        milliSeconds: 400,
                        child: CustomTextfield(
                          onSubmitted: () {
                            FocusScope.of(context).unfocus();
                            FocusScope.of(context).requestFocus(focusNode2);
                          },
                          focusNode: focusNode1,
                          textInputAction: TextInputAction.next,
                          controller: nameController,
                          capitalization: TextCapitalization.words,
                          icon: AppImages.infoIcon,
                          hintText: "Enter your name",
                          isPassWord: false,
                          textType: TextInputType.text,
                        ),
                      ),
                      const SizedBox(height: 15),
                      FadeInAnimation(
                        milliSeconds: 400,
                        child: CustomTextfield(
                          onSubmitted: () {
                            FocusScope.of(context).unfocus();
                            FocusScope.of(context).requestFocus(focusNode3);
                          },
                          focusNode: focusNode2,
                          textInputAction: TextInputAction.next,
                          controller: emailController,
                          capitalization: TextCapitalization.none,
                          icon: AppImages.emailIcon,
                          hintText: "Enter your email",
                          isPassWord: false,
                          textType: TextInputType.emailAddress,
                        ),
                      ),
                      const SizedBox(height: 15),
                      FadeInAnimation(
                        milliSeconds: 450,
                        child: CustomTextfield(
                          focusNode: focusNode3,
                          textInputAction: TextInputAction.done,
                          controller: passwordController,
                          capitalization: TextCapitalization.none,
                          icon: AppImages.lockIcon,
                          hintText: "Enter your password",
                          isPassWord: true,
                          textType: TextInputType.text,
                        ),
                      ),
                      const SizedBox(height: 60),
                      FadeInAnimation(
                        milliSeconds: 500,
                        child: MyCustomColorButton(
                          isEnabled: true,
                          loading: ref.watch(authVmProvider).loading,
                          onTap: () {
                            ref
                                .read(authVmProvider)
                                .registerUser(
                                  email: emailController.text,
                                  password: passwordController.text,
                                  context: context,
                                  name: nameController.text,
                                );
                          },
                          title: "Register",
                        ),
                      ),
                      const SizedBox(height: 20),
                      FadeInAnimation(
                        milliSeconds: 550,
                        child: MyCustomSimpleButton(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          title: "Login",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
