import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class CartBubbleWidget extends ConsumerStatefulWidget {
  const CartBubbleWidget({super.key});

  @override
  ConsumerState<CartBubbleWidget> createState() => _CartBubbleWidgetState();
}

class _CartBubbleWidgetState extends ConsumerState<CartBubbleWidget> {
  int _currentIndex = 0;
  bool _showClearConfirmation = false;

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartController);
    final selectedTab = ref.watch(selectedTabIndexProvider);

    // Flatten all cart products from all shops into a single list
    final allProducts = <CartProduct>[];
    for (var cartItem in cartState.cartItems) {
      allProducts.addAll(cartItem.cartProduct);
    }

    // Don't show bubble if cart is empty
    if (allProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    // Check if we're on the cart tab of the bottom navigation
    // Only hide if selectedTab is 3 AND we can actually navigate (meaning we're in bottom nav context)
    final navigator = Navigator.maybeOf(context);
    final canPop = navigator?.canPop() ?? false;

    // Hide on cart tab only if we're in the main navigation (not on a pushed page)
    if (selectedTab == 3 && !canPop) {
      return const SizedBox.shrink();
    }

    // Adjust bottom positioning based on whether we're on a pushed page
    // Modal bottom sheets need to be above the bottom navbar (100.h)
    // Pages with bottom nav bar (dashboard) need more space (100.h)
    // Pushed pages without bottom nav bar need less space (24.h)

    // Check if we're in a modal bottom sheet by checking if there's a ModalRoute
    final modalRoute = ModalRoute.of(context);
    final isModal = modalRoute != null && modalRoute.settings.name == null;

    final bottomPosition = isModal ? 100.h : (canPop ? 24.h : 100.h);

    return Positioned(
      bottom: bottomPosition,
      left: 16.w,
      right: 16.w,
      child: AnimatedSlide(
        offset: allProducts.isEmpty ? const Offset(0, 2) : Offset.zero,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: AnimatedOpacity(
          opacity: allProducts.isEmpty ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Container(
            height: allProducts.length > 1
                ? 75.h
                : 65.h, // Increased height for indicator
            decoration: BoxDecoration(
              color: isDarkMode()
                  ? Colors.black.withOpacity(0.85)
                  : Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: isDarkMode()
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                width: 1,
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    // Scrollable Product Section (Expanded)
                    Expanded(
                      child: allProducts.length == 1
                          ? _buildCartItemCard(context, allProducts.first)
                          : CarouselSlider.builder(
                              itemCount: allProducts.length,
                              options: CarouselOptions(
                                height: 65.h,
                                viewportFraction: 1.0,
                                autoPlay: false, // Manual scrolling only
                                enableInfiniteScroll: allProducts.length > 1,
                                scrollPhysics: allProducts.length > 1
                                    ? const AlwaysScrollableScrollPhysics()
                                    : const NeverScrollableScrollPhysics(),
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    _currentIndex = index;
                                    _showClearConfirmation =
                                        false; // Reset when changing items
                                  });
                                },
                              ),
                              itemBuilder: (context, index, realIndex) {
                                final product = allProducts[index];
                                return _buildCartItemCard(context, product);
                              },
                            ),
                    ),

                    Gap(8.w),

                    // Vertical Divider
                    Container(
                      width: 1,
                      height: 40.h,
                      color: isDarkMode()
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.2),
                    ),

                    Gap(8.w),

                    // Static View Cart / Clear Cart Section
                    _buildStaticActionButtons(context),
                  ],
                ),

                // Dot indicator for multiple items
                if (allProducts.length > 1) ...[
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      allProducts.length > 5 ? 5 : allProducts.length,
                      (index) {
                        if (index == 4 && allProducts.length > 5) {
                          // Show "+X" for more than 5 items
                          return Container(
                            margin: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              '+${allProducts.length - 4}',
                              style: TextStyle(
                                fontSize: 8.sp,
                                fontWeight: FontWeight.w600,
                                color: colors(context).primaryColor,
                              ),
                            ),
                          );
                        }
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          width: _currentIndex == index ? 8.w : 5.w,
                          height: 5.h,
                          decoration: BoxDecoration(
                            color: _currentIndex == index
                                ? colors(context).primaryColor
                                : isDarkMode()
                                    ? Colors.white.withOpacity(0.3)
                                    : Colors.grey.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(2.5.r),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartProduct product) {
    return Row(
      children: [
        // Circular Thumbnail (Reduced Size)
        Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDarkMode()
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.withOpacity(0.1),
          ),
          child: ClipOval(
            child: product.thumbnail != null && product.thumbnail!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.thumbnail!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Center(
                      child: SizedBox(
                        width: 15.w,
                        height: 15.h,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors(context).primaryColor,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Icon(
                      Icons.shopping_bag_outlined,
                      color: colors(context).primaryColor?.withOpacity(0.5),
                      size: 18.sp,
                    ),
                  )
                : Icon(
                    Icons.shopping_bag_outlined,
                    color: colors(context).primaryColor?.withOpacity(0.5),
                    size: 18.sp,
                  ),
          ),
        ),

        Gap(10.w),

        // Product Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle(context).bodyText.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  Gap(4.w),
                  // Quantity Badge
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: colors(context).primaryColor?.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      'x ${product.quantity}',
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: colors(context).primaryColor,
                          ),
                    ),
                  ),
                ],
              ),
              Gap(2.h),
              // View Product Link (No underline, with arrow)
              GestureDetector(
                onTap: () {
                  // Navigate to parent product details page instead of variant details
                  context.nav.pushNamed(
                    Routes.getParentProductViewRouteName(
                        AppConstants.appServiceName),
                    arguments: product.id,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Product',
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 11.sp,
                            color: colors(context).primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    Gap(2.w),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 10.sp,
                      color: colors(context).primaryColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStaticActionButtons(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final offset = (child.key as ValueKey<int>).value == 2
              ? const Offset(1.0, 0.0) // Clear Cart comes from Right
              : const Offset(-1.0, 0.0); // View Cart comes from Left
          return SlideTransition(
            position: Tween<Offset>(
              begin: offset,
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        },
        child: _showClearConfirmation
            ? Row(
                key: const ValueKey(2),
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Clear Cart Confirmation Button
                  GestureDetector(
                    onTap: () async {
                      // Clear entire cart
                      await ref.read(cartController.notifier).clearLocalCart();
                      setState(() {
                        _showClearConfirmation = false;
                      });
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'Clear',
                        style: AppTextStyle(context).bodyTextSmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                      ),
                    ),
                  ),
                  Gap(6.w),
                  // Cancel Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showClearConfirmation = false;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: isDarkMode()
                            ? Colors.white.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 14.sp,
                        color: isDarkMode() ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                key: const ValueKey(1),
                mainAxisSize: MainAxisSize.min,
                children: [
                  // View Cart Button
                  GestureDetector(
                    onTap: () {
                      // Navigate to cart page using route (works from any page)
                      context.nav.pushNamed(
                        Routes.getMyCartViewRouteName(
                            AppConstants.appServiceName),
                        arguments: [false, false],
                      );
                    },
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: colors(context).primaryColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'View Cart',
                        style: AppTextStyle(context).bodyTextSmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                      ),
                    ),
                  ),
                  Gap(6.w),
                  // X Button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showClearConfirmation = true;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(6.r),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 14.sp,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
