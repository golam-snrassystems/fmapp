// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
    this.padding,
    this.maxLines = 2,
    this.flex = 3,
    this.textColor,
  });

  final Category category;
  final void Function()? onTap;
  final EdgeInsets? padding;
  final int maxLines;
  final int flex;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    // bool isDark = isDarkMode();
    return Padding(
      padding: padding ?? EdgeInsets.all(4.0.r),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.w),
              width: 84.w,
              height: 84.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.transparent,
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: category.thumbnail,
                  fit: BoxFit.contain,
                  memCacheWidth: 450,
                  memCacheHeight: 450,
                  placeholder: (context, url) =>
                      const SizedBox.shrink(),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(2.0.r).copyWith(top: 0),
              child: SizedBox(
                width: 90.w,
                height: 48.h, // Fixed height for up to 2 lines without layout shift
                child: AutoSizeText(
                  category.name,
                  maxLines: maxLines,
                  minFontSize: 8,
                  softWrap: true,
                  wrapWords: false,
                  textAlign: TextAlign.center,
                  style: AppTextStyle(context).bodyText.copyWith(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                      color: textColor), // Semibold for category names
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
