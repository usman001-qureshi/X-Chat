import 'dart:io';
import 'package:chat_app/view/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import '../../../controller/helpers/bottomsheet/image_picker_bottomsheet.dart';
import '../../../controller/helpers/dialogues/confirmation_dialogue.dart';
import '../../../controller/helpers/vm/view_model.dart';

final settingVmProvider = ChangeNotifierProvider<SettingVm>((ref) {
  return SettingVm();
});

class SettingVm extends ViewModel {
  SettingVm();

  File? imageFile;

  void showFeatureUnderDevelopmentToast() {
    Fluttertoast.showToast(
      msg: "This feature is not available yet!",
      gravity: ToastGravity.CENTER,
      textColor: Colors.white,
      backgroundColor: AppColors.textFiledBg,
    );
  }

  Future pickImageThroughGallery() async {
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedImage != null) {
      imageFile = File(pickedImage.path);
      notifyListeners();
    }
  }

  Future pickImageThroughCamera() async {
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );
    if (pickedImage != null) {
      imageFile = File(pickedImage.path);
      notifyListeners();
    }
  }

  void showImagePickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      context: context,
      builder: (BuildContext context1) {
        return ImagePickerBottomSheet();
      },
    );
  }

  void showConfirmationDialogue({
    required BuildContext context,
    required String title,
    required String message,
    required String onTapTitle,
    required Future<void> Function() onTap,
    required Color onTapColor,
    required Color titleColor,
  }) async {
    showDialog(
      context: (context),
      builder: (BuildContext context) {
        return ConfirmationDialogue(
          onTap: onTap,
          title: title,
          message: message,
          buttonColor: onTapColor,
          titleColor: titleColor,
        );
      },
    );
  }
}
