import 'dart:ui';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart' as dash;
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/components/ecommerce/lazy_image_loader.dart';

class BannerWidget extends ConsumerStatefulWidget {
  final dash.Dashboard dashboardData;
  final Color? backgroundColor;
  const BannerWidget({super.key, required this.dashboardData, this.backgroundColor});

  @override
  ConsumerState<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends ConsumerState<BannerWidget> {
  void _handleBannerClick(dash.Banner banner) {
    if (!banner.isClickable) return;

    if (banner.clickType == 'products') {
      // Navigate to products/variants
      final totalItems = banner.variantIds.length + banner.productIds.length;

      if (totalItems == 0) {
        // No products selected, do nothing
        return;
      } else if (totalItems == 1) {
        // Single item - navigate directly
        if (banner.variantIds.isNotEmpty) {
          // Navigate to variant details
          context.nav.pushNamed(
            Routes.getProductDetailsRouteName(AppConstants.appServiceName),
            arguments: banner.variantIds.first,
          );
        } else if (banner.productIds.isNotEmpty) {
          // Navigate to parent product page
          context.nav.pushNamed(
            Routes.getParentProductViewRouteName(AppConstants.appServiceName),
            arguments: banner.productIds.first,
          );
        }
      } else {
        // Multiple items - use AdVariantsLayout
        final featuredAd = FeaturedAd(
          id: banner.id,
          title: banner.title ?? 'Products',
          mediaUrl: banner.thumbnail,
          mediaType: 'image',
          variantIds: banner.variantIds,
          productIds: banner.productIds,
          isActive: true,
          useAsPush: false,
          clickType: 'products',
          isClickableConfig: true,
        );

        context.nav.pushNamed(
          Routes.getAdVariantsRouteName(AppConstants.appServiceName),
          arguments: featuredAd,
        );
      }
    } else if (banner.clickType == 'page') {
      // Navigate to specific page
      _navigateToPage(banner.targetPage, banner.targetPageId);
    }
  }

  void _navigateToPage(String? targetPage, int? targetPageId) {
    if (targetPage == null || targetPageId == null) return;

    switch (targetPage) {
      case 'category':
        context.nav.pushNamed(
          Routes.getProductsViewRouteName(AppConstants.appServiceName),
          arguments: [
            targetPageId, // categoryId
            'Category', // categoryName
            null, // sortType
            null, // subCategoryId
            null, // shopName
            [], // subCategories
            <int>[], // variantIds
          ],
        );
        break;
      case 'flash_sale':
        context.nav.pushNamed(
          Routes.flashSaleDetails,
          arguments: [targetPageId, 'Flash Sale'],
        );
        break;
      case 'special_category':
        // Need to get special category from dashboard
        final specialCategory = widget.dashboardData.specialCategories
            ?.cast<SpecialCategory?>()
            .firstWhere(
              (sc) => sc?.id == targetPageId,
              orElse: () => null,
            );
        if (specialCategory != null) {
          context.nav.pushNamed(
            Routes.getSpecialCategoryViewAllRouteName(
                AppConstants.appServiceName),
            arguments: specialCategory,
          );
        }
        break;
      case 'blog':
        context.nav.pushNamed(
          Routes.blogDetails,
          arguments: targetPageId,
        );
        break;
      case 'story':
        // Need to get story from dashboard
        Story? story;
        if (widget.dashboardData.storySections != null) {
          for (final section in widget.dashboardData.storySections!) {
            final found = section.stories.cast<Story?>().firstWhere(
                  (s) => s?.id == targetPageId,
                  orElse: () => null,
                );
            if (found != null) {
              story = found;
              break;
            }
          }
        }
        if (story != null && story.isClickable && story.variants.isNotEmpty) {
          context.nav.pushNamed(
            Routes.getStoryVariantsRouteName(AppConstants.appServiceName),
            arguments: story,
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();

    // Return empty widget if banners not loaded yet
    if (widget.dashboardData.banners == null ||
        widget.dashboardData.banners!.isEmpty) {
      return SizedBox(height: 0.h);
    }
    return Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? Colors.transparent,
        border: Border.all(
          color: widget.backgroundColor ?? Colors.transparent,
          width: 0,
        ),
      ),
      child: Column(
        children: [
          CarouselSlider.builder(
            itemCount: widget.dashboardData.banners!.length,
            itemBuilder: (context, index, realIndex) {
              final banner = widget.dashboardData.banners![index];

              return GestureDetector(
              onTap: () => _handleBannerClick(banner),
              child: Card(
                elevation: 4, // Just like Material Card
                margin: EdgeInsets.only(
                    bottom: 10.0.h, left: 5.0.w, right: 5.0.w, top: 6.0.h),
                color:
                    Colors.transparent, // So that inner Container's color works
                shadowColor: isDark
                    ? Colors.black12
                    : const Color(0xFFBFCEE2), // soft bottom shadow
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Container(
                  // padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    // color: Colors.white, // Needed for shadow to show up
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: isDark
                                  ? Colors.grey.shade600
                                  : const Color(0xFFBFCEE2), // exact CSS color
                              offset: const Offset(0, 2), // like 0 2px
                              blurRadius: 10, // like 10px
                              spreadRadius: 0, // like 0
                            ),
                          ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Blurred background
                        LazyImageLoader(
                          imageUrl: banner.thumbnail,
                          size: ImageSize.large,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        // Main image on top
                        LazyImageLoader(
                          imageUrl: banner.thumbnail,
                          size: ImageSize.large,
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          options: CarouselOptions(
            enlargeCenterPage: true,
            height: 150.0.h,
            autoPlay: true,
            enlargeStrategy: CenterPageEnlargeStrategy.height,
            autoPlayInterval: const Duration(milliseconds: 2500),
            viewportFraction: 0.8,
            enlargeFactor: 0.35,
            onPageChanged: (index, reason) {
              ref.read(currentPageController.notifier).state = index;
            },
          ),
        ),
        Gap(2.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.dashboardData.banners!.length,
            (index) {
              final isSelected = ref.watch(currentPageController) == index;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.symmetric(horizontal: 2.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors(context).primaryColor
                      : colors(context).primaryColor!.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(24.r),
                ),
                height: 10.h,
                width: isSelected ? 18.w : 10.w,
              );
            },
          ),
        ),
        Gap(20.h),
      ],
    ),
  );
}
}
