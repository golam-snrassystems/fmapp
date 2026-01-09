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
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class PopularProductCard extends ConsumerStatefulWidget {
  final ProductVariant variant;
  final void Function()? onTap;
  final double? width;
  final double? paddingRight;
  final EdgeInsets? margin;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onFavoriteToggle;
  final bool hideCartButton;
  
  const PopularProductCard({
    super.key,
    required this.variant,
    required this.onTap,
    this.width,
    this.paddingRight,
    this.margin,
    this.boxShadow,
    this.onFavoriteToggle,
    this.hideCartButton = false,
  });

  @override
  ConsumerState<PopularProductCard> createState() => _PopularProductCardState();
}

class _PopularProductCardState extends ConsumerState<PopularProductCard> {
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.variant.isFavorite;
  }

  @override
  void didUpdateWidget(PopularProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant.isFavorite != widget.variant.isFavorite) {
      setState(() {
        isFavorite = widget.variant.isFavorite;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    return Padding(
      padding: widget.margin ?? EdgeInsets.only(right: widget.paddingRight ?? 10.w),
      child: Material(
        borderRadius: BorderRadius.circular(8.0.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(8.0.r),
          onTap: widget.onTap,
          child: Container(
            width: widget.width ?? 220.w,
            decoration: BoxDecoration(
                color: GlobalFunction.getContainerColor(),
                borderRadius: BorderRadius.circular(8.0.r),
                border: isDark
                    ? Border.all(color: Colors.white.withValues(alpha: 0.2))
                    : null,
                boxShadow: widget.boxShadow ?? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: 6,
                  fit: FlexFit.tight,
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 180.h,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(widget.variant.thumbnail),
                            fit: BoxFit.cover,
                          )
                        ),
                        alignment: AlignmentGeometry.bottomCenter,
                        padding: EdgeInsets.all(2.r),
                        child: Column(
                          children: [

                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if(widget.variant.discountPercentage != 0)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 2.w, vertical: 1.h),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(13.r),
                                        color: EcommerceAppColor.red,
                                      ),
                                      child: Text(
                                        '-${widget.variant.discountPercentage.toStringAsFixed(0)}%',
                                        style:
                                        AppTextStyle(context).bodyTextSmall.copyWith(
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w500,
                                          color: colors(context).light,
                                        ),
                                      ),
                                    )
                                ],
                              ),
                            ),
                            Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15.r),
                                      color: EcommerceAppColor.white),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.star_rounded,
                                        size: 16.sp,
                                        color: EcommerceAppColor.carrotOrange,
                                      ),
                                      Text(
                                        widget.variant.averageRating.toStringAsFixed(1),
                                        style: AppTextStyle(context)
                                            .bodyTextSmall
                                            .copyWith(
                                            color: EcommerceAppColor.black,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 10.sp),
                                      ),
                                      Gap(5.w),
                                      Text(
                                        '(${widget.variant.reviewsCount})',
                                        style: AppTextStyle(context)
                                            .bodyTextSmall
                                            .copyWith(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF617986)
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                // Container(
                                //   padding: EdgeInsets.symmetric(
                                //       horizontal: 5.w, vertical: 2.h),
                                //   decoration: BoxDecoration(
                                //       borderRadius: BorderRadius.circular(15.r),
                                //       color: EcommerceAppColor.white),
                                //   child: Text(
                                //     '${widget.variant.stock} Stock',
                                //     style: AppTextStyle(context)
                                //         .bodyTextSmall
                                //         .copyWith(
                                //         color: EcommerceAppColor.black,
                                //         fontWeight: FontWeight.w500,
                                //         fontSize: 10.sp),
                                //   ),
                                // )
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Positioned(
                      //   top: 6.h,
                      //   right: 6.w,
                      //   child: Container(
                      //       padding: const EdgeInsets.all(4),
                      //       decoration: BoxDecoration(
                      //           shape: BoxShape.circle,
                      //           color: Colors.white,
                      //           boxShadow: [
                      //             BoxShadow(
                      //               color: Colors.black.withValues(alpha: 0.16),
                      //               spreadRadius: 1,
                      //               blurRadius: 10,
                      //               offset: const Offset(0, 1),
                      //             ),
                      //           ]),
                      //       child: Image.asset(
                      //         "assets/png/heart.png",
                      //         width: 22.w,
                      //       )),
                      // ),
                      // if (product.discountPercentage != 0)
                      //   Positioned(
                      //     top: 6.h,
                      //     left: 6.w,
                      //     child: Container(
                      //       padding: EdgeInsets.symmetric(
                      //           horizontal: 4.w, vertical: 1.h),
                      //       decoration: BoxDecoration(
                      //         borderRadius: BorderRadius.circular(30.r),
                      //         color: EcommerceAppColor.red,
                      //       ),
                      //       child: Text(
                      //         '-${product.discountPercentage}%',
                      //         style:
                      //             AppTextStyle(context).bodyTextSmall.copyWith(
                      //                   fontSize: 10.sp,
                      //                   fontWeight: FontWeight.w500,
                      //                   color: colors(context).light,
                      //                 ),
                      //       ),
                      //     ),
                      //   ),
                      if (widget.variant.stock == 0) ...[
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5.r),
                              color: Colors.black.withValues(alpha: 0.6),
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
                  ),
                ),
                Flexible(
                  flex: 4,
                  fit: FlexFit.tight,
                  child: Padding(
                    padding: EdgeInsets.all(8.0.r).copyWith(bottom: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Gap(2.h),
                        Text(
                          widget.variant.fullName,
                          style: AppTextStyle(context)
                              .bodyText
                              .copyWith(fontWeight: FontWeight.w400, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.variant.shortDescription.isNotEmpty) ...[
                          Gap(2.h),
                          Text(
                            widget.variant.shortDescription,
                            style: AppTextStyle(context)
                                .bodyTextSmall
                                .copyWith(
                                  fontSize: 11.sp,
                                  color: colors(context).bodyTextSmallColor?.withValues(alpha: 0.7),
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        // if (widget.variant.deliveryWindow != null) ...[
                        //   Gap(4.h),
                        //   _buildDeliveryWindowBadge(context),
                        // ],
                        Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Visibility(
                                  visible: widget.variant.discountPrice > 0,
                                  child: Text(
                                    GlobalFunction.price(
                                      ref: ref,
                                      price: widget.variant.price.toString(),
                                    ),
                                    style: AppTextStyle(context)
                                        .bodyText
                                        .copyWith(
                                          color: EcommerceAppColor.lightGray,
                                          decoration:
                                              TextDecoration.lineThrough,
                                          decorationColor:
                                              EcommerceAppColor.lightGray,
                                          fontSize: 12.sp,
                                      fontWeight: FontWeight.w400
                                        ),
                                  ),
                                ),
                                Gap(2.w),
                                if (widget.variant.discountPrice > 0) ...[
                                  Text(
                                    GlobalFunction.price(
                                      ref: ref,
                                      price: widget.variant.discountPrice.toString(),
                                    ),
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14
                                            ),
                                  ),
                                ] else ...[
                                  Text(
                                    GlobalFunction.price(
                                      ref: ref,
                                      price: widget.variant.price.toString(),
                                    ),
                                    style:
                                        AppTextStyle(context).bodyText.copyWith(
                                              fontWeight: FontWeight.w700,
                                          fontSize: 14
                                            ),
                                  ),
                                ],
                              ],
                            ),
                            // Cart controls (hide if hideCartButton is true)
                            if (!widget.hideCartButton)
                              Consumer(
                                builder: (context, ref, child) {
                                  // Watch cart state to rebuild when cart changes
                                  ref.watch(cartControllerProvider);
                                  final cartQuantity = ref.read(cartControllerProvider.notifier).getCartItemQuantity(
                                    productId: widget.variant.productId,
                                    productVariantId: widget.variant.id,
                                  );
                                  
                                  if (cartQuantity != null) {
                                    return IncrementDecrementButton(
                                      productQuantity: cartQuantity,
                                      minQuantity: 1,
                                      maxQuantity: widget.variant.stock,
                                      increment: () {
                                        ref.read(cartControllerProvider.notifier).increment(
                                          productId: widget.variant.productId,
                                          productVariantId: widget.variant.id,
                                        );
                                      },
                                      decrement: () {
                                        ref.read(cartControllerProvider.notifier).decrement(
                                          productId: widget.variant.productId,
                                          productVariantId: widget.variant.id,
                                        );
                                      },
                                    );
                                  }
                                  
                                  return IncrementButton(
                                    buttonColor: widget.variant.stock <= 0 ? Colors.blue.shade300 : null,
                                    iconColor: widget.variant.stock <= 0 ? Colors.white : null,
                                    onTap: widget.variant.stock <= 0 ? null : () {
                                      ref
                                          .refresh(selectedProductColorIndex.notifier)
                                          .state;
                                      ref
                                          .refresh(selectedProductSizeIndex.notifier)
                                          .state;
                                      showModalBottomSheet(
                                        isScrollControlled: true,
                                        isDismissible: false,
                                        barrierColor: colors(context)
                                          .accentColor!
                                          .withValues(alpha: 0.8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16.r),
                                      ),
                                      context: context,
                                      builder: (_) => AddToCartBottomSheet(
                                        variant: widget.variant,
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          ],
                        ),
                        Gap(widget.variant.discountPrice > 0 ? 10.h : 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryWindowBadge(BuildContext context) {
    final deliveryWindow = widget.variant.deliveryWindow;
    if (deliveryWindow == null) return const SizedBox.shrink();
    
    // Check if we have actual travel time (from Google Maps API)
    final bool hasTravelTime = deliveryWindow.estimatedDeliveryMinutes > 0;
    final String displayText = hasTravelTime 
        ? '${deliveryWindow.estimatedDeliveryMinutes} mins away'
        : deliveryWindow.name;
    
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
          // Show icon only for delivery window, not for travel time
          if (!hasTravelTime) ...[
            Icon(
              Icons.access_time_rounded,
              size: 10.sp,
              color: EcommerceAppColor.green,
            ),
            Gap(3.w),
          ],
          Flexible(
            child: Text(
              displayText,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    color: EcommerceAppColor.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 10.sp,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
