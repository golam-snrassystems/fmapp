import 'package:flutter/material.dart';
import 'package:flutter_inner_shadow/flutter_inner_shadow.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/views/eCommerce/dashboard/layouts/dashboard_layout.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/config/theme.dart';

class AppBottomNavbar extends ConsumerWidget {
  const AppBottomNavbar({
    super.key,
    required this.bottomItem,
    required this.onSelect,
  });
  final List<BottomItem> bottomItem;
  final Function(int? index) onSelect;

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Main bottom navbar
        Container(
          height: 72.h,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Colors.black.withValues(alpha: 0.8) : Colors.white,
            borderRadius: BorderRadius.zero,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: Offset(0, -5))
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.0.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                bottomItem.length,
                (index) {
                  // Skip the middle item (index 2 - search)
                  if (index == 2) {
                    return SizedBox(width: 60.w); // Space for FAB
                  }

                  return GestureDetector(
                    onTap: () {
                      onSelect(index);
                    },
                    child: _buildBottomItem(
                      bottomItem: bottomItem[index],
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
          bottom: 20.h,
          child: GestureDetector(
            onTap: () {
              onSelect(2); // Search index
            },
            child: Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ref.watch(selectedTabIndexProvider) == 2
                    ? EcommerceAppColor.orange
                    : Colors.blue.withValues(alpha: 0.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Center(
                child: SvgPicture.asset(
                  bottomItem[2].activeIcon,
                  colorFilter: ColorFilter.mode(
                      EcommerceAppColor.white, BlendMode.srcIn),
                  height: 32.w,
                  width: 32.w,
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
    final cartItems = ref.watch(cartController).cartItems;

    // Calculate total quantity across all shops
    int cartItemCount = 0;
    for (var shopCart in cartItems) {
      for (var product in shopCart.cartProduct) {
        cartItemCount += product.quantity;
      }
    }

    final isSelected = index == selectedIndex;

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
                    color: isSelected ? EcommerceAppColor.orange : Colors.transparent,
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
            // Cart badge - only show on cart icon (index 3)
            if (index == 3 && cartItemCount > 0)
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
            color: isSelected ? EcommerceAppColor.orange : EcommerceAppColor.blue,
            fontSize: 10.sp,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
