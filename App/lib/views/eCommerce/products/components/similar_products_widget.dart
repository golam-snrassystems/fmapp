// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

import '../../../../utils/is_dark_mode.dart';

class SimilarProductsWidget extends StatelessWidget {
  final ProductDetails productDetails;
  const SimilarProductsWidget({
    super.key,
    required this.productDetails,
  });

  @override
  Widget build(BuildContext context) {
    // Hide section if no related products from the same shop
    if (productDetails.relatedProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: EdgeInsets.only(
          top: 12.h), // Gap between About Product and Similar Products
      color: isDarkMode() ? colors(context).dark : colors(context).light,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 20.w, top: 16.h, bottom: 8.h),
            child: Text(
              S.of(context).similarProducts,
              style: AppTextStyle(context).title.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          SizedBox(
            height: 295.h, // Increased from 279.h to accommodate delivery badge
            child: ListView.builder(
              padding: EdgeInsets.only(left: 20.w),
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: productDetails.relatedProducts.length,
              itemBuilder: ((context, index) {
                final variant = productDetails.relatedProducts[index];

                return PopularProductCard(
                  variant: variant,
                  margin: EdgeInsets.only(
                    right: 16.w,
                    bottom: 16.h,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      spreadRadius: 2,
                      blurRadius: 4,
                      offset: Offset(0, 0),
                    ),
                  ],
                  onTap: () {
                    context.nav.popAndPushNamed(
                      Routes.getParentProductViewRouteName(
                          AppConstants.appServiceName),
                      arguments: variant.productId,
                    );
                  },
                );
              }),
            ),
          ),
          // Gap(40.h)
        ],
      ),
    );
  }
}
