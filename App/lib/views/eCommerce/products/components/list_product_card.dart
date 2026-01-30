import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/components/ecommerce/increment_decrement_button.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class ListProductCard extends ConsumerStatefulWidget {
  final ProductVariant variant;
  final void Function()? onTap;
  final void Function()? onTapRemove;
  final EdgeInsets? margin;
  const ListProductCard(
      {super.key,
      required this.variant,
      required this.onTap,
      this.onTapRemove,
      this.margin});

  @override
  ConsumerState<ListProductCard> createState() => _ListProductCardState();
}

class _ListProductCardState extends ConsumerState<ListProductCard> {
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.variant.isFavorite;
  }

  @override
  void didUpdateWidget(ListProductCard oldWidget) {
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
    return ValueListenableBuilder<Box<HiveCartModel>>(
        valueListenable:
            Hive.box<HiveCartModel>(AppConstants.cartModelBox).listenable(),
        builder: (context, cartBox, _) {
          bool inCart = false;
          late int productQuantity = 0;
          late int index = 0;
          final cartItems = cartBox.values.toList();
          for (int i = 0; i < cartItems.length; i++) {
            final cartProduct = cartItems[i];
            if (cartProduct.productId == widget.variant.id) {
              inCart = true;
              productQuantity = cartProduct.productsQTY;
              index = i;
              break;
            }
          }
          return Container(
            margin: widget.margin ??
                EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
            decoration: BoxDecoration(
                color: GlobalFunction.getContainerColor(),
                borderRadius: BorderRadius.circular(8.0.r),
                border: isDark
                    ? Border.all(color: Colors.white.withValues(alpha: 0.2))
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    spreadRadius: 0,
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]),
            // shape: RoundedRectangleBorder(
            //   borderRadius: BorderRadius.circular(8.r),
            // ),
            child: InkWell(
              borderRadius: BorderRadius.circular(8.r),
              onTap: widget.onTap,
              child: SizedBox(
                height: MediaQuery.of(context).size.height /
                    5.5, // Made taller: was 6.15
                child: Row(
                  children: [
                    _buildImageSection(context: context),
                    _buildDetailsSection(
                      context: context,
                      inCart: inCart,
                      productQuantity: productQuantity,
                      cartBox: cartBox,
                      index: index,
                      cartItems: cartItems,
                      onTapRemove: widget.onTapRemove,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }

  Widget _buildImageSection({required BuildContext context}) {
    return Flexible(
      flex: 2,
      fit: FlexFit.tight,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: widget.variant.thumbnail.isEmpty
                ? Container(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    color: Colors.grey.withValues(alpha: 0.15),
                    child: const Center(child: Icon(Icons.image_not_supported)),
                  )
                : CachedNetworkImage(
                    placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                    imageUrl: widget.variant.thumbnail,
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    fit: BoxFit.cover,
                  ),
          ),
          if (widget.variant.stock == 0)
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
          if (widget.variant.discountPercentage != 0)
            Positioned(
              top: 4.h,
              left: 4.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  color: EcommerceAppColor.red,
                ),
                child: Text(
                  '-${widget.variant.discountPercentage.toStringAsFixed(0)}%',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: colors(context).light,
                      ),
                ),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildDetailsSection(
      {required BuildContext context,
      required bool inCart,
      required int productQuantity,
      required Box<HiveCartModel> cartBox,
      required int index,
      required List<HiveCartModel> cartItems,
      Function()? onTapRemove}) {
    return Flexible(
      flex: 3,
      fit: FlexFit.tight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 8.h),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.variant.displayName,
                            style: AppTextStyle(context)
                                .bodyText
                                .copyWith(fontWeight: FontWeight.w500),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (widget.variant.shortDescription.isNotEmpty) ...[
                            Gap(2.h),
                            Text(
                              widget.variant.shortDescription,
                              style:
                                  AppTextStyle(context).bodyTextSmall.copyWith(
                                        fontSize: 11.sp,
                                        color: colors(context)
                                            .bodyTextSmallColor
                                            ?.withValues(alpha: 0.7),
                                      ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (onTapRemove != null)
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: onTapRemove,
                        child: SvgPicture.asset(Assets.svg.trash),
                      )
                  ],
                ),
                if (widget.variant.deliveryWindow != null) ...[
                  Gap(4.h),
                  _buildDeliveryWindowBadge(context),
                ],
                Gap(8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      child: Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 16.sp,
                            color: EcommerceAppColor.carrotOrange,
                          ),
                          Text(
                            widget.variant.averageRating.toStringAsFixed(1),
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Gap(5.w),
                          Text(
                            '(${widget.variant.reviewsCount})',
                            style: AppTextStyle(context)
                                .bodyTextSmall
                                .copyWith(fontWeight: FontWeight.w500),
                          )
                        ],
                      ),
                    ),
                    // Stock display commented out
                    // CircleAvatar(
                    //   radius: 2.5,
                    //   backgroundColor:
                    //       EcommerceAppColor.lightGray.withValues(alpha: 0.3),
                    // ),
                    // Text(
                    //   '${widget.variant.stock} Stock',
                    //   style: AppTextStyle(context)
                    //       .bodyTextSmall
                    //       .copyWith(fontWeight: FontWeight.w500),
                    // )
                  ],
                ),
                Gap(10.h),
                Consumer(builder: (context, ref, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          if (widget.variant.discountPrice > 0) ...[
                            Text(
                              GlobalFunction.price(
                                price: widget.variant.discountPrice.toString(),
                                ref: ref,
                              ),
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ] else ...[
                            Text(
                              GlobalFunction.price(
                                price: widget.variant.price.toString(),
                                ref: ref,
                              ),
                              style: AppTextStyle(context)
                                  .bodyText
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                          Visibility(
                            visible: widget.variant.discountPrice > 0,
                            child: Text(
                              GlobalFunction.price(
                                price: widget.variant.price.toString(),
                                ref: ref,
                              ),
                              style: AppTextStyle(context).bodyText.copyWith(
                                    color: EcommerceAppColor.lightGray,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor:
                                        EcommerceAppColor.lightGray,
                                  ),
                            ),
                          )
                        ],
                      ),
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
                                    .read(cartControllerProvider.notifier)
                                    .increment(
                                      productId: widget.variant.productId,
                                      productVariantId: widget.variant.id,
                                    );
                              },
                              decrement: () {
                                ref
                                    .read(cartControllerProvider.notifier)
                                    .decrement(
                                      productId: widget.variant.productId,
                                      productVariantId: widget.variant.id,
                                    );
                              },
                            );
                          }

                          return IncrementButton(
                            buttonColor: widget.variant.stock <= 0
                                ? Colors.blue.shade300
                                : null,
                            iconColor:
                                widget.variant.stock <= 0 ? Colors.white : null,
                            onTap: widget.variant.stock <= 0
                                ? null
                                : () {
                                    final addToCartModel = AddToCartModel(
                                      productId: widget.variant.productId,
                                      productVariantId: widget.variant.id,
                                      quantity: 1,
                                    );
                                    ref
                                        .read(cartControllerProvider.notifier)
                                        .addToCart(
                                            addToCartModel: addToCartModel);
                                  },
                          );
                        },
                      ),
                    ],
                  );
                })
              ],
            ),
            // if (product.quantity == 0)
            //   Container(
            //     decoration: BoxDecoration(
            //       color:
            //        colors(context).accentColor!.withOpacity(0.3),
            //     ),
            //   ),
          ],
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
