import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';

import '../../../config/app_constants.dart';
import '../../../config/app_text_style.dart';

class SpecialCategoryViewAllView extends ConsumerStatefulWidget {
  final SpecialCategory specialCategory;

  const SpecialCategoryViewAllView({
    super.key,
    required this.specialCategory,
  });

  @override
  ConsumerState<SpecialCategoryViewAllView> createState() =>
      _SpecialCategoryViewAllViewState();
}

class _SpecialCategoryViewAllViewState
    extends ConsumerState<SpecialCategoryViewAllView> {
  @override
  Widget build(BuildContext context) {
    final variants = widget.specialCategory.variants;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.specialCategory.title,
          style: AppTextStyle(context).title.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          variants.isEmpty
              ? Center(
                  child: Text(
                    'No products available',
                    style: AppTextStyle(context).bodyText,
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.all(16.w),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                  ),
                  itemCount: variants.length,
                  itemBuilder: (context, index) => PopularProductCard(
                    variant: variants[index],
                    onTap: () {
                      // Navigate to parent product page
                      context.nav.pushNamed(
                        Routes.getParentProductViewRouteName(
                            AppConstants.appServiceName),
                        arguments: variants[index].productId,
                      );
                    },
                  ),
                ),
          const CartBubbleWidget(),
        ],
      ),
    );
  }
}
