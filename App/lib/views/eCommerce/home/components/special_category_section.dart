import 'package:auto_size_text/auto_size_text.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'dart:math';

import '../../../../config/app_constants.dart';
import '../../../../utils/global_function.dart';
import '../../../../config/app_text_style.dart';

class SpecialCategorySection extends ConsumerStatefulWidget {
  final SpecialCategory specialCategory;
  final Color? backgroundColor;

  const SpecialCategorySection({
    super.key,
    required this.specialCategory,
    this.backgroundColor,
  });

  @override
  ConsumerState<SpecialCategorySection> createState() =>
      _SpecialCategorySectionState();
}

class _SpecialCategorySectionState
    extends ConsumerState<SpecialCategorySection> {
  List<ProductVariant> _displayVariants = [];

  @override
  void initState() {
    super.initState();
    _initDisplayVariants();
  }

  void _initDisplayVariants() {
    final allVariants = widget.specialCategory.variants;
    if (allVariants.isEmpty) {
      _displayVariants = [];
      return;
    }
    _displayVariants = allVariants.length <= 6
        ? allVariants.toList()
        : (allVariants.toList()..shuffle(Random())).take(6).toList();
  }

  @override
  void didUpdateWidget(SpecialCategorySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-initialize if the category data has changed (ID, title, OR variants)
    // The SpecialCategory model now has an improved equality operator that checks variants.
    if (oldWidget.specialCategory != widget.specialCategory) {
      _initDisplayVariants();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_displayVariants.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? GlobalFunction.getContainerColor(),
        border: Border.all(
          color: widget.backgroundColor ?? GlobalFunction.getContainerColor(),
          width: 0,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 16.h).copyWith(right: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: AutoSizeText(
                    widget.specialCategory.title,
                    maxLines: 1,
                    minFontSize: 12,
                    style: AppTextStyle(context).title.copyWith(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w700,
                          color: GlobalFunction.getAdaptiveTextColor(
                              backgroundColor: widget.backgroundColor,
                              context: context),
                        ),
                  ),
                ),
                InkWell(
                  onTap: () => context.nav.pushNamed(
                    Routes.getSpecialCategoryViewAllRouteName(
                        AppConstants.appServiceName),
                    arguments: widget.specialCategory,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: AppTextStyle(context).bodyText.copyWith(
                                fontSize: 17.sp, // Increased from 14.sp
                                fontWeight: FontWeight.w700,
                                color: Colors.orange,
                              ),
                        ),
                        Gap(4.w),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 17.sp, // Increased from 14.sp
                          color: Colors.orange,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Gap(12.h),
          Padding(
            padding: EdgeInsets.only(left: 12.w, top: 10.h, bottom: 6.h),
            child: SizedBox(
              height: 270.h,
              child: ListView.builder(
                clipBehavior: Clip.none,
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _displayVariants.length,
                itemBuilder: (context, index) {
                  final cardWidth = MediaQuery.of(context).size.width * 0.57;
                  return PopularProductCard(
                    variant: _displayVariants[index],
                    width: cardWidth,
                    margin: EdgeInsets.only(right: 12.w, top: 4.h, bottom: 4.h),
                    onTap: () {
                      // Navigate to parent product page
                      context.nav.pushNamed(
                        Routes.getParentProductViewRouteName(
                            AppConstants.appServiceName),
                        arguments: _displayVariants[index].productId,
                      );
                    },
                  );
                },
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
