import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

import '../controllers/common/master_controller.dart';

class GlobalFunction {
  static void changeStatusBarTheme({required isDark}) {
    // Enable edge-to-edge mode while ensuring content doesn't go under system UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
    );
  }

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static void showCustomSnackbar({
    required String message,
    required bool isSuccess,
  }) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      dismissDirection: DismissDirection.startToEnd,
      backgroundColor: isSuccess
          ? colors(navigatorKey.currentState!.context).primaryColor
          : colors(navigatorKey.currentState!.context).errorColor,
      content: Text(message),
    );
    ScaffoldMessenger.of(navigatorKey.currentState!.context)
        .showSnackBar(snackBar);
  }

  static Future<void> pickImageFromGallery({required WidgetRef ref}) async {
    final picker = ImagePicker();
    await picker.pickImage(source: ImageSource.gallery).then((imageFile) {
      if (imageFile != null) {
        ref.read(selectedUserProfileImage.notifier).state = imageFile;
      }
    });
  }

  static String errorText(
      {required String fieldName, required BuildContext context}) {
    return '$fieldName ${S.of(context).isRequired}';
  }

  static String? commonValidator({
    required String value,
    required String hintText,
    required BuildContext context,
  }) {
    if (value.isEmpty) {
      return errorText(fieldName: hintText, context: context);
    }
    return null;
  }

  static String? phoneValidator({
    required String value,
    required String hintText,
    required BuildContext context,
    int? minLength,
    int? maxLength,
    bool? isPhoneRequired,
  }) {
    // Step 1: Check if input is required and empty
    if (isPhoneRequired == true && value.isEmpty) {
      return errorText(fieldName: hintText, context: context);
    }

    // Step 2: Only validate length if a value is provided
    if (value.isNotEmpty) {
      if (minLength != null && minLength > 0 && value.length < minLength) {
        return 'Please enter a valid $hintText with at least $minLength characters';
      }
      if (maxLength != null && maxLength > 0 && value.length > maxLength) {
        return 'Please enter a valid $hintText with at most $maxLength characters';
      }
    }

    return null;
  }

  static bool isEmailValid(String email) {
    if (email.isEmpty) return false;
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(email);
  }

  static String? emailValidator({
    required String value,
    required String hintText,
    required BuildContext context,
    bool isRequired = true,
  }) {
    if (value.isEmpty) {
      if (isRequired) {
        return errorText(fieldName: hintText, context: context);
      }
      return null; // Email is optional, empty is okay
    } else if (!isEmailValid(value)) {
      return 'Please enter a valid $hintText';
    }
    return null;
  }

  static String? passwordValidator({
    required String value,
    required String hintText,
    required BuildContext context,
  }) {
    if (value.isEmpty) {
      return errorText(fieldName: hintText, context: context);
    } else if (value.length < 6) {
      return 'Please enter a valid $hintText with at least 6 characters';
    }

    return null;
  }

  static Color getBackgroundColor({required BuildContext context}) {
    return isDarkMode() ? EcommerceAppColor.black : EcommerceAppColor.white;
  }

  static Color getContainerColor() {
    bool isDark = Hive.box(AppConstants.appSettingsBox)
        .get(AppConstants.isDarkTheme, defaultValue: false);

    return isDark ? Colors.black : Colors.white;
  }

  static Widget getStatusWidget(
      {required BuildContext context, required String status}) {
    final Color statusColor = getStatusWidgetColor(context: context, status: status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          status.toUpperCase()[0] + status.substring(1).toLowerCase(),
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontSize: 11.sp,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }

  static String formatDeliveryAddress({
    required BuildContext context,
    required Address address,
  }) {
    // Create a list of the address components
    List<String?> addressComponents = [
      address.addressLine,
      address.flatNo,
      address.addressLine2,
      address.area,
      address.postCode,
    ];

    // Filter out null or empty values and join them with a comma
    return addressComponents
        .where((element) =>
            element != null &&
            element.isNotEmpty) // Filter out null and empty values
        .map((element) => element!) // Safely unwrapping non-null values
        .join(", "); // Join with a comma and a space
  }

  static Color getStatusWidgetColor(
      {required BuildContext context, required String status}) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirm':
        return Colors.blue;
      case 'processing':
        return Colors.indigo;
      case 'on the way':
        return colors(context).primaryColor!;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
      case 'expired':
        return Colors.red;
      default:
        return EcommerceAppColor.gray;
    }
  }

  static double getPrice(
      {required double currentPrice, required double discountPrice}) {
    return discountPrice > 0 ? discountPrice : currentPrice;
  }

  static String price({
    required String price,
    required WidgetRef ref,
  }) {
    var currecy = ref.watch(currencyProvider);

    final String actualPrice =
        (double.parse(price) * currecy.rate).toStringAsFixed(2);
    if (currecy.position.trim() == 'prefix') {
      return '${currecy.symbol}$actualPrice';
    } else {
      return '$actualPrice${currecy.symbol}';
    }
  }

  static String formatMessageDateTime(DateTime dateTime) {
    try {
      DateTime parsedDate = dateTime.toLocal(); // Convert to local time
      return DateFormat('h:mm a, MMMM dd, yyyy').format(parsedDate);
    } catch (e) {
      return "Invalid date";
    }
  }

  static Color getAdaptiveTextColor(
      {Color? backgroundColor, required BuildContext context}) {
    if (backgroundColor == null) {
      return isDarkMode() ? Colors.white : const Color(0xFF06161C);
    }
    // Calculate luminance. > 0.5 is a light color, so we return dark text
    return backgroundColor.computeLuminance() > 0.5
        ? const Color(0xFF06161C)
        : Colors.white;
  }
}
