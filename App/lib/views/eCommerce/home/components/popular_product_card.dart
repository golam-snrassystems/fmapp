import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/components/ecommerce/increment_decrement_button.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';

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
      padding:
          widget.margin ?? EdgeInsets.only(right: widget.paddingRight ?? 10.w),
      child: Material(
        borderRadius: BorderRadius.circular(8.0.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(8.0.r),
          onTap: widget.onTap,
          child: Container(
            width: widget.width ?? 160.w,
            decoration: BoxDecoration(
                color: GlobalFunction.getContainerColor(),
                borderRadius: BorderRadius.circular(8.0.r),
                border: isDark
                    ? Border.all(color: Colors.white.withValues(alpha: 0.2))
                    : null,
                boxShadow: widget.boxShadow ??
                    [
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
                  flex: 11,
                  fit: FlexFit.tight,
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                          image: widget.variant.thumbnail.isNotEmpty
                              ? DecorationImage(
                                  image: CachedNetworkImageProvider(
                                      widget.variant.thumbnail),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        alignment: AlignmentGeometry.bottomCenter,
                        padding: EdgeInsets.all(2.r),
                        child: Column(
                          children: [
                            if (widget.variant.thumbnail.isEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 8.h),
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey.withValues(alpha: 0.8),
                                  size: 36.sp,
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (widget.variant.discountPercentage != 0)
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 2.w, vertical: 1.h),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(13.r),
                                        color: EcommerceAppColor.red,
                                      ),
                                      child: Text(
                                        '-${widget.variant.discountPercentage.toStringAsFixed(0)}%',
                                        style: AppTextStyle(context)
                                            .bodyTextSmall
                                            .copyWith(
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
                                        widget.variant.averageRating
                                            .toStringAsFixed(1),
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
                                                color: const ui.Color(0xFF617986)),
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
                  flex: 9,
                  fit: FlexFit.tight,
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Gap(2.h),
                        Text(
                          widget.variant.displayName,
                          style: AppTextStyle(context).bodyText.copyWith(
                              fontWeight: FontWeight.w400, fontSize: 12.sp),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.variant.shortDescription.isNotEmpty) ...[
                          Gap(2.h),
                          Text(
                            widget.variant.shortDescription,
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  fontSize: 11.sp,
                                  color: colors(context)
                                      .bodyTextSmallColor
                                      ?.withValues(alpha: 0.7),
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
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Visibility(
                                      visible: widget.variant.discountPrice > 0,
                                      child: Text(
                                        GlobalFunction.price(
                                          ref: ref,
                                          price:
                                              widget.variant.price.toString(),
                                        ),
                                        style: AppTextStyle(context)
                                            .bodyText
                                            .copyWith(
                                                color:
                                                    EcommerceAppColor.lightGray,
                                                decoration:
                                                    TextDecoration.lineThrough,
                                                decorationColor:
                                                    EcommerceAppColor.lightGray,
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w400),
                                      ),
                                    ),
                                    Gap(6.w),
                                    if (widget.variant.discountPrice > 0) ...[
                                      Text(
                                        GlobalFunction.price(
                                          ref: ref,
                                          price: widget.variant.discountPrice
                                              .toString(),
                                        ),
                                        style: AppTextStyle(context)
                                            .bodyText
                                            .copyWith(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13),
                                      ),
                                    ] else ...[
                                      Text(
                                        GlobalFunction.price(
                                          ref: ref,
                                          price:
                                              widget.variant.price.toString(),
                                        ),
                                        style: AppTextStyle(context)
                                            .bodyText
                                            .copyWith(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            Gap(4.w),
                            // Cart controls (hide if hideCartButton is true)
                            if (!widget.hideCartButton)
                              // Show ADD button for parent products that opens modal
                              if (widget.variant.isParentProduct)
                                GestureDetector(
                                  onTap: () {
                                    _showVariantsModal(context);
                                  },
                                  child: Container(
                                    width: 60.w,
                                    height: 32.h,
                                    decoration: BoxDecoration(
                                      color: EcommerceAppColor.orange,
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'ADD',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${widget.variant.variantsCount} ${widget.variant.variantsCount == 1 ? 'option' : 'options'}',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 8.sp,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                Consumer(
                                  builder: (context, ref, child) {
                                    // Watch cart state to rebuild when cart changes
                                    ref.watch(cartControllerProvider);
                                    final cartQuantity = ref
                                        .read(cartControllerProvider.notifier)
                                        .getCartItemQuantity(
                                          productId: widget.variant.productId,
                                          productVariantId: widget.variant.id,
                                        );

                                    if (cartQuantity != null) {
                                      return IncrementDecrementButton(
                                        productQuantity: cartQuantity,
                                        minQuantity: 1,
                                        maxQuantity: widget.variant.stock,
                                        increment: () {
                                          ref
                                              .read(cartControllerProvider
                                                  .notifier)
                                              .increment(
                                                productId:
                                                    widget.variant.productId,
                                                productVariantId:
                                                    widget.variant.id,
                                              );
                                        },
                                        decrement: () {
                                          ref
                                              .read(cartControllerProvider
                                                  .notifier)
                                              .decrement(
                                                productId:
                                                    widget.variant.productId,
                                                productVariantId:
                                                    widget.variant.id,
                                              );
                                        },
                                      );
                                    }

                                    return IncrementButton(
                                      width: 50.w,
                                      height: 26.h,
                                      fontSize: 11.sp,
                                      buttonColor: widget.variant.stock <= 0
                                          ? Colors.blue.shade300
                                          : null,
                                      iconColor: widget.variant.stock <= 0
                                          ? Colors.white
                                          : null,
                                      onTap: widget.variant.stock <= 0
                                          ? null
                                          : () {
                                              final addToCartModel =
                                                  AddToCartModel(
                                                productId:
                                                    widget.variant.productId,
                                                productVariantId:
                                                    widget.variant.id,
                                                quantity: 1,
                                              );
                                              ref
                                                  .read(cartControllerProvider
                                                      .notifier)
                                                  .addToCart(
                                                      addToCartModel:
                                                          addToCartModel);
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

  void _showVariantsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _VariantsBottomSheet(
        productId: widget.variant.productId,
      ),
    );
  }
}


class _VariantsBottomSheet extends ConsumerWidget {
  final int productId;

  const _VariantsBottomSheet({
    required this.productId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final asyncValue = ref.watch(parentProductControllerProvider(productId));

    return Stack(
      children: [
        DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
              child: Column(
                children: [
                  // Header with close button
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Available Variants',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: EcommerceAppColor.blue,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 18.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Variants list
                  Expanded(
                    child: asyncValue.when(
                      data: (parentProductResponse) {
                        final variants = parentProductResponse.variants;

                        if (variants.isEmpty) {
                          return Center(
                            child: Text(
                              'No variants available',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          controller: scrollController,
                          padding: EdgeInsets.only(
                            top: 8.h,
                            bottom: 100.h, // Add padding for cart bubble
                          ),
                          itemCount: variants.length,
                          itemBuilder: (context, index) {
                            final variant = variants[index];
                            return Container(
                              margin: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 8.h),
                              child: ListProductCard(
                                variant: variant,
                                margin: EdgeInsets.zero,
                                onTap: null,
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      error: (error, stackTrace) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 48.sp,
                              color: Colors.red[400],
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Failed to load variants',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: () {
                                ref
                                    .read(parentProductControllerProvider(productId)
                                        .notifier)
                                    .fetchParentProduct(productId);
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        // Cart Bubble positioned above the bottom navbar
        const CartBubbleWidget(),
      ],
    );
  }
}
