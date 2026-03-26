import 'package:flutter/material.dart';
import 'package:fishmongers/components/ecommerce/login_bottom_sheet.dart';
import 'package:fishmongers/components/ecommerce/signup_bottom_sheet.dart';

class AuthModalHelper {
  /// Show login modal as bottom sheet
  static Future<T?> showLoginModal<T>(BuildContext context) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => const LoginBottomSheet(),
    );
  }

  /// Show signup modal as bottom sheet
  static Future<T?> showSignUpModal<T>(BuildContext context) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => const SignUpBottomSheet(),
    );
  }
}
