import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/components/ecommerce/lazy_image_loader.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/utils/global_function.dart';

class HomeSearchSuggestionList extends ConsumerWidget {
  final List<ProductVariant> results;
  final Function(ProductVariant) onSuggestionTap;

  const HomeSearchSuggestionList({
    super.key,
    required this.results,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (results.isEmpty) return const SizedBox.shrink();

    return Container(
      constraints: BoxConstraints(maxHeight: 400.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: ListView.separated(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          itemCount: results.length,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            thickness: 0.5,
            color: Colors.grey.withOpacity(0.2),
            indent: 65.w,
          ),
          itemBuilder: (context, index) {
            final variant = results[index];
            return ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: SizedBox(
                  width: 50.w,
                  height: 50.w,
                  child: LazyImageLoader(
                    imageUrl: variant.thumbnail,
                    size: ImageSize.thumbnail,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              title: Text(
                variant.displayName,
                style: AppTextStyle(context).bodyText.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      letterSpacing: -0.2,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                GlobalFunction.price(
                  ref: ref,
                  price: variant.discountPrice > 0
                      ? variant.discountPrice.toString()
                      : variant.price.toString(),
                ),
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                    ),
              ),
              trailing: Icon(
                Icons.north_west, // Subtle arrow pointing to selection
                size: 16.sp,
                color: Colors.grey.withOpacity(0.5),
              ),
              onTap: () => onSuggestionTap(variant),
            );
          },
        ),
      ),
    );
  }
}
