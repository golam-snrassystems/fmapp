import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/theme.dart';

class AppTextStyle {
  final BuildContext context;
  AppTextStyle(this.context);

  TextStyle get title => TextStyle(
        color: colors(context).headingColor,
        fontSize: 24.sp,
        fontWeight: FontWeight.w600, // Semibold for titles
        letterSpacing: -0.5, // Tighter for large headings
      );
  TextStyle get subTitle => TextStyle(
        color: colors(context).headingColor,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600, // Semibold for subtitles
        letterSpacing: -0.3, // Slightly tighter
      );
  TextStyle get bodyText => TextStyle(
        color: colors(context).bodyTextColor,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400, // Regular for body
        letterSpacing: 0.0, // Default spacing for readability
      );
  TextStyle get bodyTextSmall => TextStyle(
        color: colors(context).bodyTextSmallColor,
        fontSize: 12.sp,
        fontWeight:
            FontWeight.w400, // Regular for small text (better readability)
        letterSpacing: 0.1, // Slightly wider for small text legibility
      );
  TextStyle get buttonText => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600, // Semibold for buttons
        letterSpacing: 0.5, // Wider for emphasis and readability
      );
  TextStyle get hintText => TextStyle(
        color: colors(context).hintTextColor,
        fontSize: 21.sp,
        fontWeight: FontWeight.w400, // Regular for hints
        letterSpacing: 0.0,
      );
  TextStyle get appBarText => TextStyle(
        color: colors(context).headingColor,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600, // Semibold for app bar
        letterSpacing: -0.2, // Slightly tighter for clean look
      );
}
