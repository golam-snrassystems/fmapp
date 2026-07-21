import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/models/eCommerce/category/price_category.dart';
import 'package:fishmongers/utils/global_function.dart';

class PriceCategoryCard extends StatelessWidget {
  final PriceCategory category;
  final VoidCallback onTap;
  final Color? textColor;
  final bool showTitle;

  const PriceCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.textColor,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150.w,
        margin: EdgeInsets.only(right: 8.w),
        child: Column(
          children: [
            Container(
              height: 160.h,
              width: 150.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: CachedNetworkImage(
                  imageUrl: category.thumbnail,
                  fit: BoxFit.fitWidth,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Image.asset(
                    'assets/images/placeholder.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            if (showTitle) ...[
              SizedBox(height: 8.h),
              Text(
                category.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: textColor ??
                          GlobalFunction.getAdaptiveTextColor(
                            backgroundColor: GlobalFunction.getContainerColor(),
                            context: context,
                          ),
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
