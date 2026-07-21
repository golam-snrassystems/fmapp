// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/models/eCommerce/shop/shop.dart';

class ShopCardCircle extends StatelessWidget {
  final Shop shop;
  final VoidCallback callback;
  const ShopCardCircle({
    super.key,
    required this.shop,
    required this.callback,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: const CircleBorder(),
      child: InkWell(
        onTap: callback,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
          ),
          height: 90.h,
          width: 150.w,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: shop.banner,
                fit: BoxFit.cover,
                memCacheWidth: 600,
                memCacheHeight: 500,
              ),
              Container(
                color: Colors.black.withValues(alpha: 0.4),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                child: Column(
                  children: [
                    Spacer(),
                    ClipOval(
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.7),
                        child: CachedNetworkImage(
                          imageUrl: shop.logo,
                          height: 40.h,
                          width: 40.w,
                          fit: BoxFit.cover,
                          memCacheWidth: 350,
                          memCacheHeight: 350,
                        ),
                      ),
                    ),
                    Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyText.copyWith(
                          color: EcommerceAppColor.white,
                          fontWeight:
                              FontWeight.w600, // Semibold for shop names
                          fontSize: 14.sp),
                    ),
                    Gap(5.h)
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
