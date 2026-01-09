import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/add_to_cart_bottom_sheet.dart';
import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/components/ecommerce/increment_decrement_button.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/product_converter.dart';

import '../../../../models/eCommerce/product/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final void Function()? onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0.r),
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                color: colors(context).accentColor!,
                offset: const Offset(0, 2),
                blurRadius: 10,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProductImage(context: context),
              _buildProductInformation(context: context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage({required BuildContext context}) {
    return Stack(
      children: [
        SizedBox(
          height: 120.h,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: CachedNetworkImage(
              imageUrl: product.thumbnail,
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (product.discountPercentage != 0)
          _buildDiscountBadge(context: context),
        if ((product.quantity ?? 0) == 0) ...[
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5.r),
                color: Colors.black.withOpacity(0.6),
              ),
              child: Center(
                child: Text(
                  'Out of Stock',
                  style: AppTextStyle(context).subTitle.copyWith(
                        color: colors(context).light,
                      ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDiscountBadge({required BuildContext context}) {
    return Positioned(
      top: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.r),
          color: EcommerceAppColor.red,
        ),
        child: Text(
          '-${product.discountPercentage}%',
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                color: colors(context).light,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }

  Widget _buildProductInformation({required BuildContext context}) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Gap(5.h),
            Text(
              '${product.name}\n',
              style: AppTextStyle(context)
                  .bodyText
                  .copyWith(fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Gap(5.h),
            // _buildDeliveryWindowBadge(context: context),
            Gap(10.h),
            _buildReviewAndSoldCount(context: context),
            Gap(product.discountPrice > 0 ? 8.h : 10.h),
            _buildPriceAndAddToCart(context: context),
          ],
        ),
        if ((product.quantity ?? 0) <= 0)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: colors(context).accentColor!.withValues(alpha: 0.4),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDeliveryWindowBadge({required BuildContext context}) {
    final variant = ProductConverter.productToVariant(product);
    final deliveryWindow = variant.deliveryWindow;
    
    if (deliveryWindow == null) {
      return const SizedBox.shrink();
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: EcommerceAppColor.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: EcommerceAppColor.green.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 12.sp,
            color: EcommerceAppColor.green,
          ),
          Gap(3.w),
          Expanded(
            child: Text(
              deliveryWindow.name,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    color: EcommerceAppColor.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewAndSoldCount({required BuildContext context}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Icons.star_rounded,
              size: 16.sp,
              color: EcommerceAppColor.carrotOrange,
            ),
            Text(
              product.rating.toString(),
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Gap(5.w),
            Text(
              '(${product.totalReviews ?? '0'})',
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            )
          ],
        ),
        CircleAvatar(
          radius: 2.5,
          backgroundColor: EcommerceAppColor.lightGray.withOpacity(0.3),
        ),
        Text(
          '${product.totalSold} Sold',
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }

  Widget _buildPriceAndAddToCart({required BuildContext context}) {
    return Consumer(builder: (context, ref, _) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              if (product.discountPrice > 0) ...[
                Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: product.discountPrice.toString(),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ] else ...[
                Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: product.price.toString(),
                  ),
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (product.discountPrice > 0) ...[
                Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: product.price.toString(),

                  ),
                  style: AppTextStyle(context).bodyText.copyWith(
                    color: EcommerceAppColor.lightGray,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: EcommerceAppColor.lightGray,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ]
            ],
          ),
          Consumer(
            builder: (context, ref, child) {
              // Watch cart state to rebuild when cart changes
              ref.watch(cartControllerProvider);
              final variant = ProductConverter.productToVariant(product);
              final cartQuantity = ref.read(cartControllerProvider.notifier).getCartItemQuantity(
                productId: variant.productId,
                productVariantId: variant.id,
              );
              
              if (cartQuantity != null) {
                return IncrementDecrementButton(
                  productQuantity: cartQuantity,
                  minQuantity: 1,
                  maxQuantity: product.quantity ?? 0,
                  increment: () {
                    ref.read(cartControllerProvider.notifier).increment(
                      productId: variant.productId,
                      productVariantId: variant.id,
                    );
                  },
                  decrement: () {
                    ref.read(cartControllerProvider.notifier).decrement(
                      productId: variant.productId,
                      productVariantId: variant.id,
                    );
                  },
                );
              }
              
              return IncrementButton(
                buttonColor: (product.quantity ?? 0) <= 0 ? Colors.blue.shade300 : null,
                iconColor: (product.quantity ?? 0) <= 0 ? Colors.white : null,
                onTap: (product.quantity ?? 0) <= 0 ? null : () {
                  ref.refresh(selectedProductSizeIndex.notifier).state;
                  ref.refresh(selectedProductColorIndex.notifier).state;
                  showModalBottomSheet(
                    isScrollControlled: true,
                    isDismissible: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    context: context,
                    builder: (_) => AddToCartBottomSheet(
                      variant: ProductConverter.productToVariant(product),
                    ),
                  );
                },
              );
            },
          )
        ],
      );
    });
  }
}
