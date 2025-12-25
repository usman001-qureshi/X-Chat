import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../view/constants/app_colors.dart';
import '../../../view/constants/app_images.dart';
import '../../../view/ui/profile/setting_vm.dart';


class ImagePickerBottomSheet extends HookConsumerWidget {


  const ImagePickerBottomSheet(
      {super.key,});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Stack(
      children: [
        Container(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.only(top: 0),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                  color: AppColors.textFiledBg,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  )),
              child: Padding(
                  padding: const EdgeInsets.only(
                      left: 15, top: 0, bottom: 5, right: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [SvgPicture.asset(AppImages.removeIcon)],
                        ),
                      ),
                      InkWell(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        onTap: () {

                            Navigator.pop(context);
                            ref.read(settingVmProvider).pickImageThroughGallery();

                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(AppImages.gallery),
                            const SizedBox(
                              width: 10,
                            ),
                            Text("Gallery",
                                style: GoogleFonts.poppins(
                                    color: AppColors.offWhite,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16)),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 18,
                      ),
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: AppColors.deviderColor,
                      ),
                      const SizedBox(
                        height: 18,
                      ),
                      InkWell(
                        splashColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        onTap: () {

                            Navigator.pop(context);
                            ref.read(settingVmProvider).pickImageThroughCamera();

                        },
                        child: Row(
                          children: [
                            SvgPicture.asset(AppImages.camera),
                            const SizedBox(
                              width: 10,
                            ),
                            Text("Camera",
                                style: GoogleFonts.poppins(
                                    color: AppColors.offWhite,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16)),
                          ],
                        ),
                      )
                    ],
                  )),
            ),
          ),
        ),
      ],
    );
  }
}
