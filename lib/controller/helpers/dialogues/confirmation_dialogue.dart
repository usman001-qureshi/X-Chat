import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../../view/ui/auth/auth_vm.dart';
class ConfirmationDialogue extends HookConsumerWidget {
  final String title;
  final String message;
  final Future<void> Function() onTap;
  final Color? titleColor;
  final Color? buttonColor;
  final String? deniedTitle;
  final String? buttonTitle;
  final bool loading;

  const ConfirmationDialogue({
    super.key,
    required this.onTap,
    this.deniedTitle,
    this.buttonTitle,
    this.titleColor,
    this.buttonColor,
    required this.title,
    required this.message,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      content: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 20,
                color: titleColor ?? Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w400,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 40),
                    maximumSize: const Size(100, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: const BorderSide(width: 1, color: Colors.white),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    deniedTitle ?? "Cancel",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(100, 40),
                    maximumSize: const Size(100, 40),
                    backgroundColor: buttonColor ?? Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: const BorderSide(
                        width: 0,
                        color: Colors.transparent,
                      ),
                    ),
                  ),
                  onPressed: () async {
                    await onTap();
                  },
                  child: ref.watch(authVmProvider).loading
                      ? Center(
                          child: LoadingAnimationWidget.progressiveDots(
                            color: buttonColor != null
                                ? buttonColor == Colors.white
                                      ? Colors.black
                                      : Colors.white
                                : Colors.black,
                            size: 15,
                          ),
                        )
                      : Text(
                          buttonTitle ?? "Yes",
                          style: GoogleFonts.poppins(
                            color: buttonColor != null
                                ? buttonColor == Colors.white
                                      ? Colors.black
                                      : Colors.white
                                : Colors.black,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
