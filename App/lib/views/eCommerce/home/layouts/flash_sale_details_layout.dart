import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/flash_sales/flash_sales_controller.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

class FlashSaleDetailsLayout extends ConsumerStatefulWidget {
  final String title;
  final int flashSaleId;

  const FlashSaleDetailsLayout({
    super.key,
    required this.title,
    required this.flashSaleId,
  });

  @override
  _FlashSaleDetailsLayoutState createState() => _FlashSaleDetailsLayoutState();
}

class _FlashSaleDetailsLayoutState
    extends ConsumerState<FlashSaleDetailsLayout> {
  @override
  void initState() {
    super.initState();
    // Fetch flash sale details when page loads
    Future.microtask(() {
      ref
          .read(flashSaleDetailsControllerProvider.notifier)
          .getFlashSalesDetails(id: widget.flashSaleId);
    });
  }

  int _calculateCrossAxisCount(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return screenWidth > 600 ? 3 : 2;
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(flashSaleDetailsControllerProvider);
    final controller = ref.watch(flashSaleDetailsControllerProvider.notifier);
    final variants = controller.variants;
    final thumbnail = controller.thumbnail;
    final endTime = controller.endTime;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _FlashSaleHeaderDelegate(
                  expandedHeight: 0.5.sh,
                  thumbnail: thumbnail,
                  title: widget.title,
                  endTime: endTime,
                  topPadding: topPadding,
                ),
              ),
              if (isLoading)
                const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator())),
              if (!isLoading && variants.isEmpty)
                const SliverFillRemaining(
                    child: Center(child: Text("No Variants Available"))),
              if (!isLoading && variants.isNotEmpty)
                SliverPadding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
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
                          hideCartButton: true,
                        );
                      },
                      childCount: variants.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _calculateCrossAxisCount(context),
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 16.h,
                      childAspectRatio: 0.70,
                    ),
                  ),
                ),
              // Add some bottom padding
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlashSaleHeaderDelegate extends SliverPersistentHeaderDelegate {
  final double expandedHeight;
  final String? thumbnail;
  final String title;
  final DateTime? endTime;
  final double topPadding;

  _FlashSaleHeaderDelegate({
    required this.expandedHeight,
    required this.thumbnail,
    required this.title,
    required this.endTime,
    required this.topPadding,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double maxExtent = this.maxExtent;
    final double minExtent = this.minExtent;
    final double delta = maxExtent - minExtent;
    final double progress = (shrinkOffset / delta).clamp(0.0, 1.0);

    // Reverse progress for image opacity (1 when expanded, 0 when collapsed)
    final double imageOpacity = (1.0 - progress).clamp(0.0, 1.0);

    // Progress for Sticky Header (0 when expanded, 1 when collapsed)
    final double headerOpacity = progress;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Expanded Image with Parallax
        if (imageOpacity > 0)
          Positioned(
            top: -shrinkOffset * 0.5, // Parallax effect
            left: 0,
            right: 0,
            bottom: 0,
            child: Opacity(
              opacity: imageOpacity,
              child: thumbnail != null && thumbnail!.isNotEmpty
                  ? Image.network(
                      thumbnail!,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey.shade100,
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade200,
                          child: Center(
                            child: Icon(Icons.image,
                                size: 50.sp, color: Colors.grey),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey.shade100,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
            ),
          ),

        // 2. Default Back Button (When Expanded)
        if (progress < 0.8)
          Positioned(
            top: topPadding + 10,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.black26,
              child: BackButton(color: Colors.white),
            ),
          ),

        // 2.5. Timer Badge (When Expanded)
        if (progress < 0.8 && endTime != null)
          Positioned(
            top: topPadding + 10,
            right: 16,
            child: _ExpandedTimerBadge(endTime: endTime!),
          ),

        // 3. Sticky Collapsed Header (Matches Flash Sale Widget UI)
        if (progress > 0.2) // Start showing earlier for smooth transition
          Opacity(
            opacity: headerOpacity,
            child: Container(
              color: Colors.white,
              padding: EdgeInsets.only(
                top: topPadding,
                bottom: 10.h,
                left: 16.w,
                right: 16.w,
              ),
              child: Row(
                children: [
                  // Back button (Black for white bg)
                  BackButton(color: Colors.black),
                  Gap(8.w),
                  Expanded(
                    child: _StickyFlashSaleWidget(
                      endTime: endTime ??
                          DateTime.now().add(const Duration(hours: 1)),
                      title: title,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => 70.h + topPadding;

  @override
  bool shouldRebuild(covariant _FlashSaleHeaderDelegate oldDelegate) {
    return oldDelegate.thumbnail != thumbnail ||
        oldDelegate.endTime != endTime ||
        oldDelegate.title != title ||
        oldDelegate.topPadding != topPadding;
  }
}

class _StickyFlashSaleWidget extends StatefulWidget {
  final DateTime endTime;
  final String title;
  const _StickyFlashSaleWidget({
    required this.endTime,
    required this.title,
  });

  @override
  State<_StickyFlashSaleWidget> createState() => _StickyFlashSaleWidgetState();
}

class _StickyFlashSaleWidgetState extends State<_StickyFlashSaleWidget> {
  late Timer timer;
  int days = 0;
  int hours = 0;
  int minutes = 0;
  int seconds = 0;

  @override
  void initState() {
    super.initState();
    _updateTime();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    if (!mounted) return;

    final now = DateTime.now();
    final remaining = widget.endTime.difference(now);

    if (remaining.isNegative) {
      timer.cancel();
      setState(() {
        days = 0;
        hours = 0;
        minutes = 0;
        seconds = 0;
      });
      return;
    }

    setState(() {
      days = remaining.inDays;
      hours = remaining.inHours.remainder(24);
      minutes = remaining.inMinutes.remainder(60);
      seconds = remaining.inSeconds.remainder(60);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle(context).bodyText.copyWith(
                        fontSize: 16.sp,
                        color: EcommerceAppColor.orange,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Gap(4.w),
              Image.asset(
                "assets/png/fire.png",
                width: 14.w,
              )
            ],
          ),
        ),
        // Compact timer badge (matches dashboard)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.access_time,
                color: Colors.white,
                size: 14.sp,
              ),
              Gap(4.w),
              Text(
                _formatDuration(),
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
    );
  }

  String _formatDuration() {
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m ${seconds}s';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else {
      return '${minutes}m ${seconds}s';
    }
  }
}

// New widget for expanded timer badge
class _ExpandedTimerBadge extends StatefulWidget {
  final DateTime endTime;
  const _ExpandedTimerBadge({required this.endTime});

  @override
  State<_ExpandedTimerBadge> createState() => _ExpandedTimerBadgeState();
}

class _ExpandedTimerBadgeState extends State<_ExpandedTimerBadge> {
  late Timer timer;
  int days = 0;
  int hours = 0;
  int minutes = 0;
  int seconds = 0;

  @override
  void initState() {
    super.initState();
    _updateTime();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  void _updateTime() {
    if (!mounted) return;

    final now = DateTime.now();
    final remaining = widget.endTime.difference(now);

    if (remaining.isNegative) {
      timer.cancel();
      setState(() {
        days = 0;
        hours = 0;
        minutes = 0;
        seconds = 0;
      });
      return;
    }

    setState(() {
      days = remaining.inDays;
      hours = remaining.inHours.remainder(24);
      minutes = remaining.inMinutes.remainder(60);
      seconds = remaining.inSeconds.remainder(60);
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time,
            color: Colors.white,
            size: 16.sp,
          ),
          Gap(6.w),
          Text(
            _formatDuration(),
            style: AppTextStyle(context).bodyText.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }

  String _formatDuration() {
    if (days > 0) {
      return '${days}d ${hours}h';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m ${seconds}s';
    }
  }
}
