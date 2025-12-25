import 'package:chat_app/view/ui/auth/auth_vm.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import 'package:loading_animation_widget/loading_animation_widget.dart';

class SplashScreen extends HookConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      ref.read(authVmProvider).checkLoginStatus(context);
      return null;
    }, []);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "X-Chat",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 32,
              ),
            ),
            SizedBox(height: 15),
            LoadingAnimationWidget.fourRotatingDots(
              color: Colors.white,
              size: 35,
            ),
          ],
        ),
      ),
    );
  }
}
