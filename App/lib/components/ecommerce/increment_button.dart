// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class IncrementButton extends StatelessWidget {
  final Color? buttonColor;
  final Color? iconColor;
  final void Function()? onTap;
  final bool showPlusIcon;
  const IncrementButton({
    super.key,
    this.buttonColor,
    this.iconColor,
    this.onTap,
    this.showPlusIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: buttonColor ?? Colors.orange,
      borderRadius: BorderRadius.circular(4.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: onTap,
        child: Container(
          height: 32.h,
          width: 32.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Center(
            child: showPlusIcon
                ? Icon(
                    Icons.add,
                    color: iconColor ?? Colors.white,
                    size: 20.sp,
                  )
                : SvgPicture.asset(
                    "assets/svg/shopping-cart-plus.svg",
                    color: iconColor ?? Colors.white,
                  ),
          ),
        ),
      ),
    );
  }
}
