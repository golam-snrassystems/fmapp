import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'dart:math';

import '../../../../config/app_constants.dart';
import '../../../../utils/global_function.dart';
import '../../../../config/app_color.dart';
import '../../../../config/app_text_style.dart';

class SpecialCategorySection extends ConsumerStatefulWidget {
  final SpecialCategory specialCategory;

  const SpecialCategorySection({
    super.key,
    required this.specialCategory,
  });

  @override
  ConsumerState<SpecialCategorySection> createState() =>
      _SpecialCategorySectionState();
}

class _SpecialCategorySectionState
    extends ConsumerState<SpecialCategorySection> {
  @override
  Widget build(BuildContext context) {
    final allVariants = widget.specialCategory.variants;

    if (allVariants.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get 10 random items or all if less than 10
    final displayVariants = allVariants.length <= 10
        ? allVariants
        : (allVariants.toList()..shuffle(Random())).take(10).toList();

    return Container(
      decoration: BoxDecoration(color: GlobalFunction.getContainerColor()),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.h).copyWith(right: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    widget.specialCategory.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle(context).title.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode()
                              ? Colors.white
                              : const Color(0xFF06161C),
                        ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.nav.pushNamed(
                    Routes.getSpecialCategoryViewAllRouteName(
                        AppConstants.appServiceName),
                    arguments: widget.specialCategory,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: AppTextStyle(context).bodyText.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: EcommerceAppColor.primary,
                            ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 18.sp,
                        color: EcommerceAppColor.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: MediaQuery.of(context).size.height / 2.8,
            child: ListView.builder(
              padding: EdgeInsets.only(left: 16.w, top: 4, bottom: 4),
              scrollDirection: Axis.horizontal,
              itemCount: displayVariants.length,
              itemBuilder: (context, index) => PopularProductCard(
                variant: displayVariants[index],
                onTap: () => context.nav.pushNamed(
                  Routes.getVariantSelectionWithScrollRouteName(
                      AppConstants.appServiceName),
                  arguments: [displayVariants[index].productId, displayVariants[index].id],
                ),
              ),
            ),
          ),
          Gap(20.h),
        ],
      ),
    );
  }

  bool isDarkMode() {
    return Theme.of(context).brightness == Brightness.dark;
  }
}
