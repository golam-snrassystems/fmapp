import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/back_button.dart';
import 'package:fishmongers/components/ecommerce/custom_cart.dart';

AppBar mainAppbar(
  BuildContext context, {
  String? title,
  bool showLeading = true,
  bool showCart = true,
  Color? leadingCircleColor,
  Color? backgroundColor,
  Function()? onBack,
  double? elevation,
}) {
  return AppBar(
    elevation: elevation,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    automaticallyImplyLeading: false,
    backgroundColor: backgroundColor,
    leading: showLeading
        ? Padding(
            padding: EdgeInsets.only(left: 16.w),
            child: backButton(context, onTap: onBack, color: leadingCircleColor),
          )
        : null,
    title: Text(title ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context)
            .textTheme
            .titleLarge
            ?.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600)),
    centerTitle: false,
    actions: [
      showCart
          ? Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: CustomCartWidget(context: context),
            )
          : SizedBox.shrink()
    ],
  );
}
