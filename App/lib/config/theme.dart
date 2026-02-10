import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_color.dart';

AppColors colors(context) => Theme.of(context).extension<AppColors>()!;

// Pure black background for dark theme
const Color _darkBackground = Color(0xFF000000);

ThemeData getAppTheme(
    {required BuildContext context, required bool isDarkTheme}) {
  AppColor appColor = AppColorManager.getColorClass(serviceName: 'grocery');
  return ThemeData(
    useMaterial3: true,
    extensions: <ThemeExtension<AppColors>>[
      AppColors(
        primaryColor: appColor.primaryColor,
        accentColor: isDarkTheme ? const Color(0xFF1e2420) : const Color(0xFFF6F7F9),
        secondaryColor: appColor.secondaryColor,
        buttonColor: appColor.buttonColor,
        bodyTextColor: isDarkTheme ? appColor.light : appColor.dark,
        light: appColor.light,
        dark: isDarkTheme ? _darkBackground : appColor.dark,
        bodyTextSmallColor:
            isDarkTheme ? const Color(0xFFF6F7F9) : appColor.bodyTextSmallColor,
        headingColor: isDarkTheme ? appColor.light : appColor.dark,
        hintTextColor: appColor.hintTextColor,
        errorColor: appColor.errorColor,
      ),
    ],
    fontFamily: 'ProximaNova',
    unselectedWidgetColor: const Color(0xFFF6F7F9),
    scaffoldBackgroundColor: isDarkTheme ? _darkBackground : const Color(0xFFFFFFFF),
    appBarTheme: AppBarTheme(
      // toolbarHeight: 80.h,
      backgroundColor: isDarkTheme ? _darkBackground : const Color(0xFFFFFFFF),
      titleTextStyle: TextStyle(
        color: isDarkTheme ? appColor.light : appColor.dark,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600, // Semibold for app bar titles
      ),
      centerTitle: false,
      elevation: 0,
      iconTheme: IconThemeData(
        color: isDarkTheme ? appColor.light : appColor.dark,
      ),
    ),
    colorScheme: ColorScheme(
      brightness: isDarkTheme ? Brightness.dark : Brightness.light,
      primary: appColor.primaryColor,
      onPrimary: const Color(0xFFFFFFFF),
      secondary: appColor.secondaryColor,
      onSecondary: const Color(0xFFFFFFFF),
      error: appColor.errorColor,
      onError: const Color(0xFFFFFFFF),
      surface: isDarkTheme ? _darkBackground : const Color(0xFFFFFFFF),
      onSurface: isDarkTheme ? appColor.light : appColor.dark,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      modalBarrierColor: isDarkTheme
          ? const Color(0xFF1e2420).withOpacity(0.8)
          : const Color(0xFFF6F7F9).withOpacity(0.8),
      backgroundColor:
          isDarkTheme ? _darkBackground : EcommerceAppColor.white,
      modalBackgroundColor:
          isDarkTheme ? _darkBackground : EcommerceAppColor.white,
      surfaceTintColor:
          isDarkTheme ? _darkBackground : EcommerceAppColor.white,
    ),
  );
}
