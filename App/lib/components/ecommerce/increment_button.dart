// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncrementButton extends StatelessWidget {
  final double? width;
  final double? height;
  final double? fontSize;
  final Color? buttonColor;
  final Color? iconColor;
  final void Function()? onTap;
  final bool showPlusIcon;
  const IncrementButton({
    super.key,
    this.width,
    this.height,
    this.fontSize,
    this.buttonColor,
    this.iconColor,
    this.onTap,
    this.showPlusIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: buttonColor ?? Colors.orange,
      borderRadius: BorderRadius.circular(8.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: onTap,
        child: Container(
          height: height ?? 32.h,
          width: width ?? (showPlusIcon ? 32.w : 65.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: showPlusIcon
                ? Icon(
                    Icons.add,
                    color: iconColor ?? Colors.white,
                    size: fontSize != null ? (fontSize! + 6) : 20.sp,
                  )
                : Text(
                    "ADD",
                    style: TextStyle(
                      color: iconColor ?? Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize ?? 13.sp,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
