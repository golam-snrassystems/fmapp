import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'package:fishmongers/components/ecommerce/increment_button.dart';
import 'package:fishmongers/components/ecommerce/increment_decrement_button.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/controllers/eCommerce/stock_notification/stock_notification_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/components/ecommerce/lazy_image_loader.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/product_details_row.dart';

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
  int _currentImageIndex = 0;
  late PageController _pageController;
  Timer? _timer;
  int _lastImageCount = 0;
  bool _isAutoscrollDisabled = false;
  bool _ignoreNextSignal = false;
  bool _isFullyVisible = false;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.variant.isFavorite;
    _pageController = PageController();
  }

  void _startTimer(int imageCount) {
    if (imageCount == _lastImageCount) return;
    _lastImageCount = imageCount;
    _timer?.cancel();

    if (imageCount > 1) {
      _scheduleNextScroll();
    }
  }

  void _scheduleNextScroll() {
    if (!mounted || _isAutoscrollDisabled || !_isFullyVisible) return;
    int delaySeconds = 4;
    _timer = Timer(Duration(seconds: delaySeconds), () {
      if (_pageController.hasClients) {
        int currentPage = _pageController.page?.round() ?? 0;
        _pageController.animateToPage(
          currentPage + 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      _scheduleNextScroll();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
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

    // Handle autoscroll logic and image lists
    Set<String> uniqueImages = {};
    if (widget.variant.thumbnail.isNotEmpty) {
      uniqueImages.add(widget.variant.thumbnail);
    }
    uniqueImages.addAll(widget.variant.images);
    List<String> imageUrls = uniqueImages.toList();

    // Listen for global interaction signals to resume autoscroll
    ref.listen(globalInteractionSignalProvider, (previous, next) {
      if (_isAutoscrollDisabled) {
        if (_ignoreNextSignal) {
          _ignoreNextSignal = false;
        } else {
          if (mounted) {
            setState(() {
              _isAutoscrollDisabled = false;
            });
            _startTimer(imageUrls.length);
          }
        }
      }
    });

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

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                margin: widget.margin ??
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 3.h),
                decoration: BoxDecoration(
                    color: GlobalFunction.getContainerColor(),
                    borderRadius: BorderRadius.circular(12.0.r),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                      width: 0.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        spreadRadius: 0,
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]),
                // shape: RoundedRectangleBorder(
                //   borderRadius: BorderRadius.circular(8.r),
                // ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8.r),
                  onTap: widget.onTap,
                  child: SizedBox(
                    height: 115.h, // Increased from 100.h
                    child: Row(
                      children: [
                        _buildImageSection(
                          context: context,
                          imageUrls: imageUrls,
                        ),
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
              ),
              if (widget.variant.discountPercentage != 0)
                Positioned(
                  top: 0.h,
                  left: 8.w,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.r),
                      color: EcommerceAppColor.red,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${widget.variant.discountPercentage.toStringAsFixed(0)}% OFF',
                      style: AppTextStyle(context)
                          .bodyTextSmall
                          .copyWith(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: colors(context).light,
                          ),
                    ),
                  ),
                )
            ],
          );
        });
  }

  Widget _buildImageSection({
    required BuildContext context,
    required List<String> imageUrls,
  }) {
    if (imageUrls.isEmpty) imageUrls.add('');

    return Flexible(
      flex: 2,
      fit: FlexFit.tight,
      child: Stack(
        children: [
          VisibilityDetector(
            key: Key('list_product_card_${widget.variant.id}'),
            onVisibilityChanged: (info) {
              final isFullyVisible = info.visibleFraction == 1.0;
              if (isFullyVisible != _isFullyVisible) {
                _isFullyVisible = isFullyVisible;
                if (_isFullyVisible && !_isAutoscrollDisabled) {
                  _startTimer(imageUrls.length);
                } else if (!_isFullyVisible) {
                  _timer?.cancel();
                }
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
            child: imageUrls.length > 1
                ? Listener(
                    onPointerDown: (_) {
                      _ignoreNextSignal = true;
                      if (!_isAutoscrollDisabled) {
                        setState(() {
                          _isAutoscrollDisabled = true;
                        });
                      }
                      _timer?.cancel();
                    },
                    child: PageView.builder(
                      controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentImageIndex = index % imageUrls.length;
                      });
                    },
                    itemBuilder: (context, index) {
                      final actualIndex = index % imageUrls.length;
                      return LazyImageLoader(
                        imageUrl: imageUrls[actualIndex],
                        size: ImageSize.medium,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      );
                    },
                  ),
                )
                : widget.variant.thumbnail.isEmpty
                    ? Container(
                        height: MediaQuery.of(context).size.height,
                        width: MediaQuery.of(context).size.width,
                        color: Colors.grey.withValues(alpha: 0.15),
                        child: const Center(
                            child: Icon(Icons.image_not_supported)),
                      )
                    : LazyImageLoader(
                        imageUrl: imageUrls.first,
                        size: ImageSize.medium,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
            ),
          ),
          if (imageUrls.length > 1)
            Positioned(
              bottom: 5.h,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: imageUrls.asMap().entries.map((entry) {
                  return Container(
                    width: 5.w,
                    height: 5.w,
                    margin: EdgeInsets.symmetric(horizontal: 1.5.w),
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
          // Don't show out of stock for parent products - they have multiple variants
          if (widget.variant.stock == 0 && !widget.variant.isParentProduct)
            Positioned.fill(
              child: Consumer(
                builder: (context, ref, child) {
                  // Check subscription status
                  final isSubscribed = ref.watch(
                    stockNotificationControllerProvider.select(
                      (state) => state[widget.variant.id] ?? false,
                    ),
                  );

                  // Check subscription when widget builds
                  Future.microtask(() {
                    if (!ref
                        .read(stockNotificationControllerProvider)
                        .containsKey(widget.variant.id)) {
                      ref
                          .read(stockNotificationControllerProvider.notifier)
                          .checkSubscription(widget.variant.id);
                    }
                  });

                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      color: Colors.black.withValues(alpha: 0.6),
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
                              borderRadius: BorderRadius.circular(50.r),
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
                                  style: AppTextStyle(context)
                                      .bodyTextSmall
                                      .copyWith(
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
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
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
                            style: AppTextStyle(context).bodyText.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp, // Increased from 13.sp
                                height: 1.25,
                                letterSpacing: -0.2),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          ProductDetailsRow(
                            weight: widget.variant.weight,
                            pieces: widget.variant.pieces,
                            serves: widget.variant.serves,
                          ),
                          // Short description removed at user's request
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
                    // User requested to remove ratings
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
                Spacer(),
                Consumer(builder: (context, ref, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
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
                                    fontSize: 12.sp,
                                  ),
                            ),
                          ),
                          if (widget.variant.discountPrice > 0) ...[
                            Gap(2.h),
                          ],
                          if (widget.variant.discountPrice > 0) ...[
                            Text(
                              GlobalFunction.price(
                                price: widget.variant.discountPrice.toString(),
                                ref: ref,
                              ),
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.sp,
                                    color: Colors.blue.shade700,
                                  ),
                            ),
                          ] else ...[
                            Text(
                              GlobalFunction.price(
                                price: widget.variant.price.toString(),
                                ref: ref,
                              ),
                              style: AppTextStyle(context).bodyText.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.sp,
                                  color: Colors.blue.shade700,
                                ),
                            ),
                          ],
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

                          // Show variant selection button for parent products
                          if (widget.variant.isParentProduct) {
                            return GestureDetector(
                              onTap: () {
                                _showVariantsModal(context);
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 12.w, vertical: 8.h),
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
                            );
                          }

                          // Don't disable button for parent products - they have multiple variants
                          final isOutOfStock = widget.variant.stock <= 0 &&
                              !widget.variant.isParentProduct;
                          return IncrementButton(
                            buttonColor:
                                isOutOfStock ? Colors.blue.shade300 : null,
                            iconColor: isOutOfStock ? Colors.white : null,
                            onTap: isOutOfStock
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

  void _showNotifyMeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            Text(
              'Notify Me',
              style: AppTextStyle(context).title.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        content: Text(
          'We will notify you when "${widget.variant.displayName}" is back in stock.',
          style: AppTextStyle(context).bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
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
              Navigator.pop(dialogContext);

              // Call the API to subscribe using the controller
              final result = await ref
                  .read(stockNotificationControllerProvider.notifier)
                  .subscribe(widget.variant.id);

              debugPrint('📱 Subscribe result: $result');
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
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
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
            Text(
              'Cancel Notification',
              style: AppTextStyle(context).title.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        content: Text(
          'Do you want to cancel stock notifications for "${widget.variant.displayName}"?',
          style: AppTextStyle(context).bodyText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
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
              Navigator.pop(dialogContext);

              // Call the API to unsubscribe using the controller
              final result = await ref
                  .read(stockNotificationControllerProvider.notifier)
                  .unsubscribe(widget.variant.id);

              debugPrint('📱 Unsubscribe result: $result');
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

/// Bottom sheet widget for displaying available product variants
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
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: isDark
                              ? Colors.white.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.2),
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
                            bottom: 100.h,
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
                              color: Colors.red,
                            ),
                            Gap(16.h),
                            Text(
                              'Failed to load variants',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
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
        const CartBubbleWidget(),
      ],
    );
  }
}
