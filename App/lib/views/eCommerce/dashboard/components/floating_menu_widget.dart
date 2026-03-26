import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';

import 'package:fishmongers/utils/is_dark_mode.dart';

import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_products_view.dart';

class FloatingMenuWidget extends ConsumerStatefulWidget {
  const FloatingMenuWidget({super.key});

  @override
  ConsumerState<FloatingMenuWidget> createState() => _FloatingMenuWidgetState();
}

class _FloatingMenuWidgetState extends ConsumerState<FloatingMenuWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    _rotateAnimation =
        Tween<double>(begin: 0.0, end: 0.5).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _navigateTo(int index) {
    if (index == -1) return; // For disabled items

    // Reset menu
    _toggleMenu();

    // Change tab
    ref.read(selectedTabIndexProvider.notifier).state = index;
    ref.read(bottomTabControllerProvider).jumpToPage(index);
  }

  bool _shouldShowBulkOrders() {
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

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();

    return Positioned(
      right: 16.w,
      top: MediaQuery.of(context).size.height * 0.45, // Middle-ish
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Expanded Menu Items
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildMenuItem(
                  context: context,
                  label: "Home",
                  icon: Icons.home_rounded,
                  onTap: () => _navigateTo(0),
                  isDark: isDark,
                ),
                Gap(10.h),
                _buildMenuItem(
                  context: context,
                  label: "Profile",
                  icon: Icons.person_rounded,
                  onTap: () => _navigateTo(4),
                  isDark: isDark,
                ),
                Gap(10.h),
                if (_shouldShowBulkOrders()) ...[
                  _buildMenuItem(
                    context: context,
                    label: "Bulk Orders",
                    icon: Icons.shopping_bag_rounded,
                    onTap: () {
                      final dashboardState =
                          ref.read(dashboardControllerProvider);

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
                    },
                    isDark: isDark,
                    isDisabled: false,
                  ),
                  Gap(12.h),
                ],
              ],
            ),
          ),

          // Main Floating Button
          GestureDetector(
            onTap: _toggleMenu,
            child: Container(
              height: 50.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: colors(context).primaryColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: RotationTransition(
                turns: _rotateAnimation,
                child: Icon(
                  _isExpanded ? Icons.close : Icons.menu,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isDisabled
              ? (isDark ? Colors.grey[800] : Colors.grey[300])
              : (isDark ? Colors.grey[900] : Colors.white),
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isDisabled
                        ? Colors.grey
                        : (isDark ? Colors.white : Colors.black87),
                  ),
            ),
            Gap(8.w),
            Icon(
              icon,
              size: 20.sp,
              color: isDisabled ? Colors.grey : colors(context).primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}
