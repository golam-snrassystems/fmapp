import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_products_view.dart';

class BulkOrdersFloatingButton extends ConsumerStatefulWidget {
  const BulkOrdersFloatingButton({super.key});

  @override
  ConsumerState<BulkOrdersFloatingButton> createState() =>
      _BulkOrdersFloatingButtonState();
}

class _BulkOrdersFloatingButtonState
    extends ConsumerState<BulkOrdersFloatingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Animation controller for pulse effect
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Pulse animation for attention
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // Start repeating pulse animation
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  bool _shouldShowBulkOrders() {
    // Only show on home tab (index 0)
    final currentTab = ref.watch(selectedTabIndexProvider);
    if (currentTab != 0) {
      return false;
    }

    final dashboardState = ref.watch(dashboardControllerProvider);

    return dashboardState.maybeWhen(
      data: (dashboard) {
        // Check: if currentCity is detected and exists in cities list with active enquiry, show button
        if (dashboard.currentCity == null || dashboard.cities == null) {
          return false;
        }

        return dashboard.cities!.any(
          (city) =>
              city.name.trim().toLowerCase() ==
                  dashboard.currentCity!.trim().toLowerCase() &&
              city.hasActiveEnquiry,
        );
      },
      orElse: () => false,
    );
  }

  void _navigateToBulkOrders() {
    final dashboardState = ref.read(dashboardControllerProvider);

    dashboardState.whenData((dashboard) {
      if (dashboard.currentCity != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BulkProductsView(
              city: dashboard.currentCity!,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldShowBulkOrders()) {
      return const SizedBox.shrink();
    }

    // Check if cart has items to position button above cart bubble
    final cartState = ref.watch(cartController);
    final allProducts = <CartProduct>[];
    for (var cartItem in cartState.cartItems) {
      allProducts.addAll(cartItem.cartProduct);
    }

    // If cart has items, position above cart bubble (165.h = 100.h navbar + 65.h cart bubble height)
    // If cart is empty, position just above navbar (100.h)
    final bottomPosition = allProducts.isEmpty ? 100.h : 175.h;

    return Positioned(
      right: 16.w,
      bottom: bottomPosition,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value,
            child: GestureDetector(
              onTapDown: (_) {
                _animationController.stop();
                setState(() {});
              },
              onTapUp: (_) {
                _navigateToBulkOrders();
                _animationController.repeat(reverse: true);
              },
              onTapCancel: () {
                _animationController.repeat(reverse: true);
              },
              child: Container(
                height: 68.h,
                width: 68.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors(context).primaryColor ?? Colors.blue,
                      (colors(context).primaryColor ?? Colors.blue)
                          .withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: (colors(context).primaryColor ?? Colors.blue)
                          .withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'BULK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      'ORDERS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
