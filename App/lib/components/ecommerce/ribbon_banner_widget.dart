import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/ribbon_banner/ribbon_banner.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';

/// Ribbon banner widget that displays above the bottom navbar
/// Cycles through multiple banners with fade animation
class RibbonBannerWidget extends StatefulWidget {
  final List<RibbonBanner> ribbonBanners;

  const RibbonBannerWidget({
    super.key,
    required this.ribbonBanners,
  });

  @override
  State<RibbonBannerWidget> createState() => _RibbonBannerWidgetState();
}

class _RibbonBannerWidgetState extends State<RibbonBannerWidget> {
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Only start timer if there are multiple banners
    if (widget.ribbonBanners.length > 1) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.ribbonBanners.length;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: _RibbonBannerItem(
        key: ValueKey<int>(_currentIndex),
        ribbonBanner: widget.ribbonBanners[_currentIndex],
      ),
    );
  }
}

/// Individual ribbon banner item
class _RibbonBannerItem extends ConsumerWidget {
  final RibbonBanner ribbonBanner;

  const _RibbonBannerItem({
    super.key,
    required this.ribbonBanner,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Parse hex color strings
    Color backgroundColor = _parseColor(ribbonBanner.backgroundColor);
    Color textColor = _parseColor(ribbonBanner.textColor);

    return GestureDetector(
      onTap: ribbonBanner.shouldBeClickable
          ? () => _handleTap(context, ref)
          : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: backgroundColor,
        ),
        child: Center(
          child: Text(
            ribbonBanner.text,
            style: TextStyle(
              color: textColor,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      // Remove # if present
      String colorString = hexColor.replaceAll('#', '');
      // Add FF for full opacity if not present
      if (colorString.length == 6) {
        colorString = 'FF$colorString';
      }
      return Color(int.parse(colorString, radix: 16));
    } catch (e) {
      // Fallback to default colors
      return Colors.red;
    }
  }

  void _handleTap(BuildContext context, WidgetRef ref) {
    final ribbon = ribbonBanner;

    if (ribbon.clickType == 'page' &&
        ribbon.targetPage != null &&
        ribbon.targetPageId != null) {
      // Navigate to specific page based on target type
      switch (ribbon.targetPage) {
        case 'blog':
          context.nav.pushNamed(Routes.blogDetails, arguments: ribbon.targetPageId);
          break;

        case 'flash_sale':
          context.nav.pushNamed(
            Routes.flashSaleDetails,
            arguments: [ribbon.targetPageId, ribbon.text],
          );
          break;

        case 'category':
          context.nav.pushNamed(
            Routes.getProductsViewRouteName(AppConstants.appServiceName),
            arguments: [
              ribbon.targetPageId, // categoryId
              ribbon.text, // categoryName
              null, // sortType
              null, // subCategoryId
              null, // shopName
              <SubCategory>[], // subCategories
              <int>[], // variantIds
            ],
          );
          break;

        case 'special_category':
          final dashboard = ref.read(dashboardControllerProvider).value;
          if (dashboard?.specialCategories != null) {
            final specialCategory = dashboard!.specialCategories!
                .cast<SpecialCategory?>()
                .firstWhere(
                  (sc) => sc?.id == ribbon.targetPageId,
                  orElse: () => null,
                );
            if (specialCategory != null) {
              context.nav.pushNamed(
                Routes.getSpecialCategoryViewAllRouteName(
                    AppConstants.appServiceName),
                arguments: specialCategory,
              );
            }
          }
          break;

        case 'story':
          final dashboard = ref.read(dashboardControllerProvider).value;
          Story? story;
          if (dashboard?.storySections != null) {
            for (final section in dashboard!.storySections!) {
              final found = section.stories.cast<Story?>().firstWhere(
                    (s) => s?.id == ribbon.targetPageId,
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

        default:
          debugPrint('Unknown target page: ${ribbon.targetPage}');
      }
    } else {
      // Handle products navigation - same logic as Ad widget
      final totalItems = ribbon.variantIds.length + ribbon.productIds.length;

      if (totalItems == 1) {
        if (ribbon.variantIds.isNotEmpty) {
          // Single Variant -> Product Details View
          context.nav.pushNamed(
            Routes.getProductDetailsRouteName(AppConstants.appServiceName),
            arguments: ribbon.variantIds.first,
          );
        } else if (ribbon.productIds.isNotEmpty) {
          // Single Parent Product -> Parent Product View
          context.nav.pushNamed(
            Routes.getParentProductViewRouteName(AppConstants.appServiceName),
            arguments: ribbon.productIds.first,
          );
        }
      } else if (totalItems > 1) {
        // Multiple items -> Convert ribbon to FeaturedAd and navigate to ad variants display
        // This reuses the existing ad variants view
        final adFromRibbon = FeaturedAd(
          id: ribbon.id,
          title: ribbon.text,
          mediaUrl: '', // Not needed for variants view
          mediaType: 'image',
          isActive: ribbon.isActive,
          clickType: 'products',
          targetPage: null,
          targetPageId: null,
          variantIds: ribbon.variantIds,
          productIds: ribbon.productIds,
          useAsPush: false,
          isClickableConfig: true,
        );
        
        context.nav.pushNamed(
          Routes.getAdVariantsRouteName(AppConstants.appServiceName),
          arguments: adFromRibbon,
        );
      }
    }
  }
}
