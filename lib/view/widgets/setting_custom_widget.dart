
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_images.dart';


class SettingCustomRow extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;
  final IconData? iconData;

  const SettingCustomRow(
      {super.key,
        required this.onTap,
        required this.title,
        required this.icon,this.iconData});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: (){
        onTap();
      },
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  iconData!=null?Icon(iconData,):
                  SvgPicture.asset(icon),
                  const SizedBox(
                    width: 10,
                  ),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),

              SvgPicture.asset(AppImages.forwordArrow)
            ],
          ),
          const SizedBox(
            height: 17,
          ),
          Container(
            height: 1,
            width: double.infinity,
            color: AppColors.deviderColor,
          ),
          const SizedBox(
            height: 17,
          ),
        ],
      ),
    );
  }
}
