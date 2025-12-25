import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';

class CustomTextfield extends StatelessWidget {
  final String hintText;
  final String icon;
  final String? value;
  final bool isPassWord;
  final TextInputType textType;
  final TextCapitalization capitalization;
  final TextEditingController controller;
  final TextInputAction? textInputAction;
  FocusNode? focusNode;
  VoidCallback? onSubmitted;

  CustomTextfield({
    super.key,
    required this.icon,
    required this.hintText,
    required this.isPassWord,
    this.focusNode,
    this.onSubmitted,
    this.value = "",
    required this.textType,
    required this.capitalization,
    required this.controller,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    // controller.text=value??"";
    bool showPass = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          height: 44,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.textFiledBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(width: 1, color: AppColors.textFiledBorder),
          ),
          child: Row(
            children: [
              hintText.contains("name")
                  ? Icon(Icons.edit, color: AppColors.offWhite)
                  : SvgPicture.asset(icon),
              const SizedBox(width: 8),
              Container(height: 20, width: 1, color: AppColors.textFiledBorder),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  focusNode: focusNode ?? FocusNode(),
                  onFieldSubmitted: (_) {
                    if (onSubmitted != null) {
                      onSubmitted!();
                    }
                  },
                  obscureText: isPassWord ? !showPass : false,
                  // initialValue: value??"",
                  cursorColor: AppColors.offWhite,
                  controller: controller,
                  textCapitalization: capitalization,
                  keyboardType: textType,
                  textInputAction: textInputAction,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: AppColors.offWhite,
                  ),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    hintText: hintText,
                    hintStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: AppColors.hintText,
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  setState(() {
                    showPass = !showPass;
                  });
                },
                child: Visibility(
                  visible: isPassWord,
                  child: SvgPicture.asset(
                    showPass == true
                        ? AppImages.eyeOnIcon
                        : AppImages.eyeOffIcon,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class RegistrationTextFields extends HookConsumerWidget {
  final String label;
  final String hintText;
  final String? value;
  final TextInputType textType;
  final TextCapitalization capitalization;
  final TextEditingController controller;
  final bool? readOnly;
  final VoidCallback? onTap;
  final TextInputAction? textInputAction;
  FocusNode? focusNode;
  VoidCallback? onSubmitted;

  RegistrationTextFields({
    super.key,
    required this.hintText,
    this.readOnly = false,
    this.textInputAction,
    required this.controller,
    this.value = "",
    required this.label,
    required this.textType,
    this.onTap,
    this.focusNode,
    this.onSubmitted,
    required this.capitalization,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool showPassword = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: AppColors.offWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (label == "Username" && readOnly != true)
                  Text(
                    " (ALL LOWER CASE)",
                    style: GoogleFonts.poppins(
                      color: AppColors.redColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              height: 44,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.textFiledBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(width: 1, color: AppColors.textFiledBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      focusNode: focusNode ?? FocusNode(),
                      onFieldSubmitted: (_) {
                        if (onSubmitted != null) {
                          onSubmitted!();
                        }
                      },
                      obscureText: label == "Password" ? !showPassword : false,
                      // initialValue: value??"",
                      onTap: onTap ?? () {},
                      readOnly: readOnly ?? false,
                      cursorColor: AppColors.offWhite,
                      controller: controller,
                      style: GoogleFonts.poppins(
                        color: Colors.white
                      ),
                      textCapitalization: capitalization,
                      keyboardType: textType,
                      textInputAction: textInputAction ?? TextInputAction.next,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        hintText: hintText,
                        hintStyle: GoogleFonts.poppins(
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () {
                      setState(() {
                        showPassword = !showPassword;
                      });
                    },
                    child: Visibility(
                      visible: label == "Password",
                      child: SvgPicture.asset(
                        showPassword == true
                            ? AppImages.eyeOnIcon
                            : AppImages.eyeOffIcon,
                      ),
                    ),
                  ),

                  Visibility(
                    visible:
                        readOnly == true &&
                        label != "Username" &&
                        label != "Date of Birth",
                    child: Icon(
                      Icons.arrow_forward_ios_sharp,
                      color: AppColors.offWhite,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
