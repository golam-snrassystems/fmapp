import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/flash_sales/flash_sales_controller.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

/// Flash sales section displaying countdown timer and variants grid
class FlashSalesSection extends ConsumerStatefulWidget {
  final RunningFlashSale flashSale;
  final Color? backgroundColor;

  const FlashSalesSection({
    super.key,
    required this.flashSale,
    this.backgroundColor,
  });

  @override
  ConsumerState<FlashSalesSection> createState() => _FlashSalesSectionState();
}

class _FlashSalesSectionState extends ConsumerState<FlashSalesSection> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateTimer();
    });
  }

  void _updateTimer() {
    final end = widget.flashSale.endDateTime;
    if (end == null) {
      setState(() => _remaining = Duration.zero);
      return;
    }

    final now = DateTime.now();
    final remaining = end.difference(now);

    if (remaining.isNegative) {
      _timer.cancel();
      setState(() => _remaining = Duration.zero);
    } else {
      setState(() => _remaining = remaining);
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m ${seconds}s';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else {
      return '${minutes}m ${seconds}s';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Don't show if no variants or expired
    if (widget.flashSale.variants == null ||
        widget.flashSale.variants!.isEmpty ||
        _remaining.isNegative) {
      return const SizedBox.shrink();
    }

    bool isDark = isDarkMode();
    final variants = widget.flashSale.variants!.take(6).toList(); // Show only 6

    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.transparent,
        border: Border.all(
          color: widget.backgroundColor ?? Colors.transparent,
          width: 0,
        ),
      ),
      padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timer Header
          _buildTimerHeader(isDark),
          Gap(12.h),

          // Horizontal scrollable variants list (like popular products)
          SizedBox(
            height: 220.h,
            child: ListView.builder(
              clipBehavior: Clip.none,
              padding: EdgeInsets.only(left: 16.w, top: 10.h, bottom: 10.h),
              scrollDirection: Axis.horizontal,
              itemCount: variants.length,
              itemBuilder: (context, index) {
                return PopularProductCard(
                  variant: variants[index],
                  onTap: () {
                    // Navigate to parent product page
                    context.nav.pushNamed(
                      Routes.getParentProductViewRouteName(
                          AppConstants.appServiceName),
                      arguments: variants[index].productId,
                    );
                  },
                  hideCartButton: false, // Show cart button
                );
              },
            ),
          ),

          // View All Button
          if (widget.flashSale.variants!.length > 6)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _navigateToDetails,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: GlobalFunction.getAdaptiveTextColor(
                            backgroundColor: widget.backgroundColor,
                            context: context)
                        .withValues(alpha: 0.1),
                    side: BorderSide(
                      color: GlobalFunction.getAdaptiveTextColor(
                              backgroundColor: widget.backgroundColor,
                              context: context)
                          .withValues(alpha: 0.2),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.r)),
                  ),
                  child: Text(
                    'View All (${widget.flashSale.variants!.length} items)',
                    style: AppTextStyle(context).bodyTextSmall.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: GlobalFunction.getAdaptiveTextColor(
                              backgroundColor: widget.backgroundColor,
                              context: context),
                        ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimerHeader(bool isDark) {
    return GestureDetector(
      onTap: _navigateToDetails,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.orange.shade600,
              Colors.deepOrange.shade700,
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            // Flash Sale Icon
            Icon(
              Icons.flash_on,
              color: Colors.white,
              size: 24.sp,
            ),
            Gap(8.w),

            // Title
            Expanded(
              child: Text(
                widget.flashSale.name ?? 'Flash Sale',
                style: AppTextStyle(context).bodyText.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
            ),

            Gap(8.w),

            // Timer
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    color: Colors.white,
                    size: 14.sp,
                  ),
                  Gap(4.w),
                  Text(
                    _formatDuration(_remaining),
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetails() async {
    // Check if id is not null before proceeding
    final flashSaleId = widget.flashSale.id;
    if (flashSaleId == null) return;

    // Pre-fetch data before navigation to avoid placeholder flash
    await ref
        .read(flashSaleDetailsControllerProvider.notifier)
        .getFlashSalesDetails(id: flashSaleId);

    if (mounted) {
      context.nav.pushNamed(
        Routes.flashSaleDetails,
        arguments: [flashSaleId, widget.flashSale.name],
      );
    }
  }
}
