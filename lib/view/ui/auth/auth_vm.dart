import 'package:chat_app/view/ui/auth/login_screen.dart';
import 'package:chat_app/view/ui/bottom_navigationbar/my_bottom_navigationbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hooks_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../controller/helpers/dialogues/error_dialogue.dart';
import '../../../controller/helpers/vm/view_model.dart';

final authVmProvider = ChangeNotifierProvider<AuthVm>((ref) {
  return AuthVm();
});

class AuthVm extends ViewModel {
  AuthVm();

  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> login(String email, String pass, BuildContext context) async {
    if (!checkController(email, pass)) {
      showErrorDialog(
        context,
        "Invalid input",
        "Please enter both email and password",
      );
      return;
    }

    showLoading();

    try {
      final AuthResponse response = await supabase.auth.signInWithPassword(
        email: email,
        password: pass,
      );

      if (response.user == null) {
        showErrorDialog(
          context,
          "Login failed",
          "No account found with this email.",
        );
        hideLoading();
        return;
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MyBottomNavigationBar()),
          (route) => false,
        );
      }
    } on AuthException catch (e) {
      // Supabase-specific authentication errors
      showErrorDialog(context, "Login failed", getReadableError(e, true));
    } catch (e) {
      // Generic error
      showErrorDialog(
        context,
        "Something went wrong",
        "Unable to login. Please try again later.",
      );
      if (kDebugMode) print("Login error: $e");
    } finally {
      hideLoading();
    }
  }

  Future<void> registerUser({
    required String email,
    required String password,
    required String name,
    required BuildContext context,
  }) async {
    showLoading();

    try {
      bool isEmailAndPassAvailable = checkController(email, password);
      if (!isEmailAndPassAvailable) {
        showToast("Please enter all the required fields");
      } else {
        final AuthResponse response = await supabase.auth.signUp(
          email: email,
          password: password,
        );

        if (response.user == null) {
          showToast("Registration failed. Please try again.");
          return;
        }

        final user = response.user!;
        try {
          // Insert user data into Supabase table
          await supabase.from('usersData').insert({
            'user_id': user.id,
            'email': email,
            "name": name,
          });
          hideLoading();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => MyBottomNavigationBar()),
            (route) => false,
          );
        } catch (e) {
          if (kDebugMode) print('Error inserting data: $e');
          showToast("Error saving user data. Please try again.");
        }
      }
    } on AuthException catch (e) {
      print("errror while registering user ${e}");
      showToast(getReadableError(e, false));
    } catch (e) {
      if (kDebugMode) print('Error registering user: $e');
      showToast("Registration failed. Please try again.");
    } finally {
      hideLoading();
    }
  }

  bool checkController(String email, String password) {
    if (email.isEmpty) {
      return false;
    }
    if (password.isEmpty) {
      return false;
    }
    return true;
  }

  String getReadableError(AuthException e, bool fromLogin) {
    switch (e.message) {
      case 'User already registered':
        return "This email is already registered. Please login.";
      case 'Invalid password':
        return "The password provided is not valid.";
      case 'Invalid login credentials':
        return "Incorrect email or password.";
      case 'User not found':
        return "No account found with this email.";
      default:
        return fromLogin
            ? "Login failed. Please check your details and try again."
            : "Registration failed. Please check your details and try again.";
    }
  }

  void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return ErrorDialogue(
          onTap: () => Navigator.pop(context),
          title: title,
          message: message,
        );
      },
    );
  }

  void showToast(String message, {ToastGravity gravity = ToastGravity.TOP}) {
    Fluttertoast.showToast(
      toastLength: Toast.LENGTH_LONG,
      msg: message,
      gravity: gravity,
      backgroundColor: Colors.black,
      textColor: Colors.white,
    );
  }

  Future<void> checkLoginStatus(BuildContext context) async {
    final user = supabase.auth.currentUser;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (user != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MyBottomNavigationBar()),
          (route) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (route) => false,
        );
      }
    });
  }
}
