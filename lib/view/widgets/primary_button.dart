import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../constants/app_colors.dart';
import 'button_animation.dart';

class MyCustomColorButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool loading;
  final bool isEnabled;

  const MyCustomColorButton({
    super.key,
    required this.onTap,
    required this.title,
    required this.loading,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return ButtonAnimationWidget(
      onTap: () {
        if (isEnabled) {
          onTap();
        }
      },
      child: Container(
        height: 44,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            colors: isEnabled
                ? [AppColors.darkPurple.withOpacity(0.80), AppColors.red]
                : [AppColors.blackText, AppColors.grey],
          ),
        ),
        child: Center(
          child: loading
              ? LoadingAnimationWidget.progressiveDots(
                  color: AppColors.offWhite,
                  size: 30,
                )
              : Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
        ),
      ),
    );
  }
}

class MyCustomSimpleButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final Color? themeColor;
  final bool? loading;

  const MyCustomSimpleButton({
    super.key,
    required this.onTap,
    required this.title,
    this.themeColor,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ButtonAnimationWidget(
      onTap: () {
        onTap();
      },
      child: Container(
        height: 44,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            width: 1,
            color: themeColor ?? AppColors.textFiledBorder,
          ),
          borderRadius: BorderRadius.circular(10),
          color: Colors.transparent,
        ),
        child: Center(
          child: loading == true
              ? Center(
                  child: LoadingAnimationWidget.progressiveDots(
                    color: AppColors.red,
                    size: 30,
                  ),
                )
              : Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: themeColor ?? Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
        ),
      ),
    );
  }
}
