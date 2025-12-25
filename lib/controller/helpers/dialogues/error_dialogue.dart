import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../view/constants/app_colors.dart';

class ErrorDialogue extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onTap;

  const ErrorDialogue(
      {super.key,
        required this.onTap,
        required this.title,
        required this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        contentPadding: EdgeInsets.zero,
        backgroundColor: AppColors.blackBg,
        content: Container(

          width: double.infinity,
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10,),
              Text(
                title,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500, fontSize: 18, color: Colors.white),
              ),
              const SizedBox(
                height: 20,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w400, fontSize: 14, color: Colors.white),
              ),
              const SizedBox(
                height: 15,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(

                      onPressed: () {
                        onTap();
                      },
                      child: Text(
                        "Ok",
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500),
                      )),
                ],
              ),
              SizedBox(height: 10,),
            ],
          ),
        ));
  }
}
