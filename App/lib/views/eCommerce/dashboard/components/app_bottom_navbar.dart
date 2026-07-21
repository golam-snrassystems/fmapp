import 'package:flutter/material.dart';
import 'package:flutter_inner_shadow/flutter_inner_shadow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/views/eCommerce/dashboard/layouts/dashboard_layout.dart';

class AppBottomNavbar extends ConsumerStatefulWidget {
  const AppBottomNavbar({
    super.key,
    required this.bottomItem,
    required this.onSelect,
  });
  final List<BottomItem> bottomItem;
  final Function(int? index) onSelect;

  @override
  ConsumerState<AppBottomNavbar> createState() => _AppBottomNavbarState();
}

class _AppBottomNavbarState extends ConsumerState<AppBottomNavbar>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late AnimationController _textSlideController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _textSlideAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for the bulk orders button (faster)
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Shimmer animation for the bulk orders button (faster)
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _shimmerController,
        curve: Curves.easeInOut,
      ),
    );

    // Text slide animation - slides in from right, pauses, slides out to left
    _textSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000), // Total: 0.8s in + 2.4s pause + 0.8s out
    );

    _textSlideAnimation = TweenSequence<double>([
      // Slide in from right (100 to 0) - 20% of time (800ms)
      TweenSequenceItem(
        tween: Tween<double>(begin: 100.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 20,
      ),
      // Stay in center - 60% of time (2400ms)
      TweenSequenceItem(
        tween: ConstantTween<double>(0.0),
        weight: 60,
      ),
      // Slide out to left (0 to -100) - 20% of time (800ms)
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: -100.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 20,
      ),
    ]).animate(_textSlideController);

    // Start animations
    _pulseController.repeat(reverse: true);
    _shimmerController.repeat();
    _textSlideController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    _textSlideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if any item is a bulk orders button
    final hasBulkOrders = widget.bottomItem.any((item) => item.isBulkOrders);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Main bottom navbar
        Container(
          height: 72.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withValues(alpha: 0.8)
                : Colors.white,
            borderRadius: BorderRadius.zero,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: Offset(0, -5))
            ],
          ),
          child: hasBulkOrders
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Left side items (Home, Categories, Search, Account)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: List.generate(
                            widget.bottomItem.length - 1, // Exclude bulk orders
                            (index) {
                              // Skip the middle item (index 2 - search)
                              if (index == 2) {
                                return SizedBox(width: 60.w); // Space for FAB
                              }

                              return GestureDetector(
                                onTap: () {
                                  widget.onSelect(index);
                                },
                                child: _buildBottomItem(
                                  bottomItem: widget.bottomItem[index],
                                  index: index,
                                  context: context,
                                  ref: ref,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    // Bulk Orders button on the right with animation
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: GestureDetector(
                            onTap: () {
                              widget.onSelect(widget.bottomItem.length - 1);
                            },
                            child: _buildBottomItem(
                              bottomItem: widget.bottomItem[widget.bottomItem.length - 1],
                              index: widget.bottomItem.length - 1,
                              context: context,
                              ref: ref,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                )
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.0.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(
                      widget.bottomItem.length,
                      (index) {
                        // Skip the middle item (index 2 - search)
                        if (index == 2) {
                          return SizedBox(width: 60.w); // Space for FAB
                        }

                        return GestureDetector(
                          onTap: () {
                            widget.onSelect(index);
                          },
                          child: _buildBottomItem(
                            bottomItem: widget.bottomItem[index],
                            index: index,
                            context: context,
                            ref: ref,
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),

        // Floating Search Button
        Positioned(
          bottom: 30.h,
          child: GestureDetector(
            onTap: () {
              widget.onSelect(2); // Search index
            },
            child: Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ref.watch(selectedTabIndexProvider) == 2
                    ? EcommerceAppColor.orange
                    : null,
                gradient: ref.watch(selectedTabIndexProvider) == 2
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF6FA1FF),
                          Color(0xFF2C74FF),
                        ],
                      ),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.black.withValues(alpha: 0.8)
                      : Colors.white,
                  width: 5.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: SvgPicture.asset(
                  widget.bottomItem[2].activeIcon,
                  colorFilter: const ColorFilter.mode(
                      EcommerceAppColor.white, BlendMode.srcIn),
                  height: 28.w,
                  width: 28.w,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomItem({
    required BottomItem bottomItem,
    required int index,
    required BuildContext context,
    required WidgetRef ref,
  }) {
    final int selectedIndex = ref.watch(selectedTabIndexProvider);
    final isSelected = bottomItem.targetIndex != null && bottomItem.targetIndex == selectedIndex;

    // Special styling for Bulk Orders button (rightmost)
    if (bottomItem.isBulkOrders) {
      return AnimatedBuilder(
        animation: Listenable.merge([_shimmerAnimation, _textSlideAnimation]),
        builder: (context, child) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  EcommerceAppColor.blue,
                  EcommerceAppColor.blue.withOpacity(0.8),
                  EcommerceAppColor.blue,
                ],
                stops: [
                  _shimmerAnimation.value - 0.3,
                  _shimmerAnimation.value,
                  _shimmerAnimation.value + 0.3,
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.r),
                bottomLeft: Radius.circular(20.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: EcommerceAppColor.blue.withOpacity(0.4),
                  blurRadius: 12,
                  offset: Offset(-2, 0),
                  spreadRadius: 1,
                ),
                BoxShadow(
                  color: EcommerceAppColor.blue.withOpacity(0.2),
                  blurRadius: 20,
                  offset: Offset(-4, 0),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipRect(
              child: Transform.translate(
                offset: Offset(_textSlideAnimation.value, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'BULK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'ORDERS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.3),
                            offset: Offset(0, 1),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    // Check if this is a cart item (by name)
    final isCartItem = bottomItem.name.toLowerCase().contains('cart');
    
    // Calculate cart badge count
    int cartItemCount = 0;
    if (isCartItem) {
      final cartItems = ref.watch(cartController).cartItems;
      for (var shopCart in cartItems) {
        for (var product in shopCart.cartProduct) {
          cartItemCount += product.quantity;
        }
      }
    }

    // Regular bottom nav items
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            InnerShadow(
              shadows: [
                if (isSelected)
                  Shadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 2,
                      offset: Offset(1, 2))
              ],
              child: Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                    color: isSelected
                        ? EcommerceAppColor.orange
                        : Colors.transparent,
                    shape: BoxShape.circle),
                child: Center(
                  child: SvgPicture.asset(
                    colorFilter: ColorFilter.mode(
                        isSelected ? EcommerceAppColor.white : Colors.grey,
                        BlendMode.srcIn),
                    isSelected ? bottomItem.activeIcon : bottomItem.icon,
                    height: 24.w,
                    width: 24.w,
                  ),
                ),
              ),
            ),
            // Cart badge - only show on cart icon
            if (isCartItem && cartItemCount > 0)
              Positioned(
                right: -4.w,
                top: -4.h,
                child: Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                  constraints: BoxConstraints(
                    minWidth: 18.w,
                    minHeight: 18.w,
                  ),
                  child: Center(
                    child: Text(
                      cartItemCount > 99 ? '99+' : cartItemCount.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          bottomItem.name,
          style: TextStyle(
            color:
                isSelected ? EcommerceAppColor.orange : EcommerceAppColor.blue,
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600, // Semibold for all nav labels
          ),
        ),
      ],
    );
  }
}
