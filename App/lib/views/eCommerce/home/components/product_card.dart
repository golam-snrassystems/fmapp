import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/components/ecommerce/increment_decrement_button.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/stock_notification/stock_notification_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';

import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/product_converter.dart';

import '../../../../models/eCommerce/product/product.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final void Function()? onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  int _currentImageIndex = 0;
  late List<String> _imageUrls;

  @override
  void initState() {
    super.initState();
    _initializeImages();
  }

  @override
  void didUpdateWidget(ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.product != oldWidget.product) {
      _initializeImages();
    }
  }

  void _initializeImages() {
    final Set<String> uniqueImages = {};
    if (widget.product.thumbnail.isNotEmpty) {
      uniqueImages.add(widget.product.thumbnail);
    }
    uniqueImages.addAll(widget.product.images);
    _imageUrls = uniqueImages.toList();

    // Ensure at least one image/placeholder exists
    if (_imageUrls.isEmpty) {
      _imageUrls
          .add(''); // Use empty string to trigger placeholder logic if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0.r),
        onTap: widget.onTap,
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
          height: 100.h,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: _imageUrls.length > 1
                ? PageView.builder(
                    itemCount: _imageUrls.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                        imageUrl: _imageUrls[index],
                        fit: BoxFit.contain,
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.image_not_supported),
                      );
                    },
                  )
                : CachedNetworkImage(
                    imageUrl: _imageUrls.first,
                    fit: BoxFit.contain,
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.image_not_supported),
                  ),
          ),
        ),
        if (_imageUrls.length > 1)
          Positioned(
            bottom: 5.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _imageUrls.asMap().entries.map((entry) {
                return Container(
                  width: 6.w,
                  height: 6.w,
                  margin: EdgeInsets.symmetric(horizontal: 2.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentImageIndex == entry.key
                        ? colors(context).primaryColor
                        : Colors.grey.withOpacity(0.5),
                  ),
                );
              }).toList(),
            ),
          ),
        if (widget.product.discountPercentage != 0)
          _buildDiscountBadge(context: context),
        // Don't show out of stock for parent products - they have multiple variants
        if ((widget.product.quantity ?? 0) == 0 && (widget.product.variantsCount ?? 0) == 0) ...[
          Positioned.fill(
            child: Consumer(
              builder: (context, ref, child) {
                final variant = ProductConverter.productToVariant(widget.product);
                
                // Check subscription status
                final isSubscribed = ref.watch(
                  stockNotificationControllerProvider.select(
                    (state) => state[variant.id] ?? false,
                  ),
                );

                // Use subscription status from API response instead of separate API call
                final isSubscribed = variant.isSubscribedToStockNotification ?? false;
                
                // Update controller state if not already set
                if (!ref.read(stockNotificationControllerProvider).containsKey(variant.id)) {
                  Future.microtask(() {
                    ref.read(stockNotificationControllerProvider.notifier).state = {
                      ...ref.read(stockNotificationControllerProvider),
                      variant.id: isSubscribed,
                    };
                  });
                }

                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5.r),
                    color: Colors.black.withOpacity(0.6),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Out of Stock',
                        style: AppTextStyle(context).subTitle.copyWith(
                              color: colors(context).light,
                            ),
                      ),
                      Gap(8.h),
                      GestureDetector(
                        onTap: () {
                          if (isSubscribed) {
                            _showCancelNotificationDialog(context, ref);
                          } else {
                            _showNotifyMeDialog(context, ref);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSubscribed 
                                ? Colors.orange 
                                : colors(context).primaryColor,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSubscribed 
                                    ? Icons.notifications_active 
                                    : Icons.notifications_none,
                                size: 14.sp,
                                color: Colors.white,
                              ),
                              Gap(4.w),
                              Text(
                                isSubscribed ? 'Subscribed' : 'Notify Me',
                                style: AppTextStyle(context).bodyTextSmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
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
          '-${widget.product.discountPercentage}%',
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                color: colors(context).light,
                fontWeight: FontWeight.w600, // Semibold for discount badges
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
              '${widget.product.name}\n',
              style: AppTextStyle(context)
                  .bodyText
                  .copyWith(fontWeight: FontWeight.w600), // Semibold for product names
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Gap(5.h),
            // _buildDeliveryWindowBadge(context: context),
            Gap(10.h),
            _buildReviewAndSoldCount(context: context),
            Gap(widget.product.discountPrice > 0 ? 8.h : 10.h),
            _buildPriceAndAddToCart(context: context),
          ],
        ),
        // Don't show overlay for parent products - they have multiple variants
        if ((widget.product.quantity ?? 0) <= 0 && (widget.product.variantsCount ?? 0) == 0)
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
    final variant = ProductConverter.productToVariant(widget.product);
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
              widget.product.rating.toString(),
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Gap(5.w),
            Text(
              '(${widget.product.totalReviews ?? '0'})',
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
          '${widget.product.totalSold} Sold',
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
              if (widget.product.discountPrice > 0) ...[
                Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: widget.product.discountPrice.toString(),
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
                    price: widget.product.price.toString(),
                  ),
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (widget.product.discountPrice > 0) ...[
                Text(
                  GlobalFunction.price(
                    ref: ref,
                    price: widget.product.price.toString(),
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
              final variant = ProductConverter.productToVariant(widget.product);
              final cartQuantity =
                  ref.read(cartControllerProvider.notifier).getCartItemQuantity(
                        productId: variant.productId,
                        productVariantId: variant.id,
                      );

              if (cartQuantity != null) {
                return IncrementDecrementButton(
                  productQuantity: cartQuantity,
                  minQuantity: 1,
                  maxQuantity: widget.product.quantity ?? 0,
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

              // Don't disable button for parent products - they have multiple variants
              final isOutOfStock = (widget.product.quantity ?? 0) <= 0 && (widget.product.variantsCount ?? 0) == 0;
              return IncrementButton(
                buttonColor: isOutOfStock
                    ? Colors.blue.shade300
                    : null,
                iconColor:
                    isOutOfStock ? Colors.white : null,
                onTap: isOutOfStock
                    ? null
                    : () {
                        final variant =
                            ProductConverter.productToVariant(widget.product);
                        final addToCartModel = AddToCartModel(
                          productId: variant.productId,
                          productVariantId: variant.id,
                          quantity: 1,
                        );
                        ref
                            .read(cartControllerProvider.notifier)
                            .addToCart(addToCartModel: addToCartModel);
                      },
              );
            },
          )
        ],
      );
    });
  }

  void _showNotifyMeDialog(BuildContext context, WidgetRef ref) {
    final variant = ProductConverter.productToVariant(widget.product);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        title: Row(
          children: [
            Icon(
              Icons.notifications_active,
              color: colors(context).primaryColor,
              size: 24.sp,
            ),
            Gap(8.w),
            Expanded(
              child: Text(
                'Notify Me',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        content: Text(
          'We will notify you when "${widget.product.name}" is back in stock.',
          style: AppTextStyle(context).bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Call the API to subscribe using the controller
              final result = await ref
                  .read(stockNotificationControllerProvider.notifier)
                  .subscribe(variant.id);
              
              if (result['success']) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'You will be notified when this product is back in stock'),
                    backgroundColor: EcommerceAppColor.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Failed to subscribe'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors(context).primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Notify Me',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelNotificationDialog(BuildContext context, WidgetRef ref) {
    final variant = ProductConverter.productToVariant(widget.product);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        title: Row(
          children: [
            Icon(
              Icons.notifications_off,
              color: Colors.orange,
              size: 24.sp,
            ),
            Gap(8.w),
            Expanded(
              child: Text(
                'Cancel Notification',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
        content: Text(
          'Do you want to cancel stock notifications for "${widget.product.name}"?',
          style: AppTextStyle(context).bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Keep',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Call the API to unsubscribe using the controller
              final result = await ref
                  .read(stockNotificationControllerProvider.notifier)
                  .unsubscribe(variant.id);
              
              if (result['success']) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Notification cancelled'),
                    backgroundColor: EcommerceAppColor.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(result['message'] ?? 'Failed to cancel'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Cancel Notification',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
