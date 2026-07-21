import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/ad/bottom_modal_ad.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';
import 'package:url_launcher/url_launcher_string.dart';

class BottomModalAdSection extends ConsumerWidget {
  final BottomModalAd ad;

  const BottomModalAdSection({super.key, required this.ad});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 16.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      width: double.infinity,
      child: GestureDetector(
        onTap: () => _showAdModal(context, ref, ad),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: CachedNetworkImage(
            imageUrl: ad.thumbnailUrl,
            width: double.infinity,
            fit: BoxFit.fitWidth,
            placeholder: (context, url) => Container(
              height: 150.h,
              color: isDarkMode() ? Colors.grey[850] : Colors.grey[200],
              child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            errorWidget: (context, url, error) => Container(
              height: 150.h,
              color: isDarkMode() ? Colors.grey[850] : Colors.grey[200],
              child: const Icon(Icons.error_outline),
            ),
          ),
        ),
      ),
    );
  }

  void _showAdModal(BuildContext context, WidgetRef ref, BottomModalAd ad) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AdModalContent(ad: ad),
    );
  }
}

class _AdModalContent extends ConsumerWidget {
  final BottomModalAd ad;

  const _AdModalContent({required this.ad});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = isDarkMode();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.symmetric(vertical: 12.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          
          // Modal Image - Full Width, No Padding
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(maxHeight: 0.8.sh),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(0)), // No border radius for full width look
                child: CachedNetworkImage(
                  imageUrl: ad.modalImageUrl,
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  placeholder: (context, url) => SizedBox(
                    height: 250.h,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          // Action Button (if clickable)
          if (ad.clickType != 'none')
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _handleAdNavigation(context, ref, ad);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                ),
                child: Text(
                  'Explore Now',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handleAdNavigation(BuildContext context, WidgetRef ref, BottomModalAd ad) {
    // Location Guard
    if (ref.read(selectedLocationAddress) == null) {
      showModalBottomSheet(
        isScrollControlled: true,
        backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
        context: context,
        builder: (_) => const AddressModalBottomSheet(isLocationSelection: true),
      );
      return;
    }

    switch (ad.clickType) {
      case 'product':
        if (ad.targetId != null) {
          context.nav.pushNamed(
            Routes.getProductDetailsRouteName(AppConstants.appServiceName),
            arguments: ad.targetId,
          );
        }
        break;
      case 'category':
        if (ad.targetId != null) {
          context.nav.pushNamed(
            Routes.getProductsViewRouteName(AppConstants.appServiceName),
            arguments: [
              ad.targetId,
              ad.title ?? 'Category',
              null, null, null, <SubCategory>[], <int>[],
            ],
          );
        }
        break;
      case 'flash_sale':
        if (ad.targetId != null) {
          context.nav.pushNamed(
            Routes.flashSaleDetails,
            arguments: [ad.targetId, ad.title ?? 'Flash Sale'],
          );
        }
        break;
      case 'special_category':
        if (ad.targetId != null) {
          final dashboard = ref.read(dashboardControllerProvider).value;
          final specialCategory = dashboard?.specialCategories?.firstWhere(
            (sc) => sc.id == ad.targetId,
            orElse: () => throw Exception('Special category not found'),
          );
          if (specialCategory != null) {
            context.nav.pushNamed(
              Routes.getSpecialCategoryViewAllRouteName(AppConstants.appServiceName),
              arguments: specialCategory,
            );
          }
        }
        break;
      case 'story':
        if (ad.targetId != null) {
          final dashboard = ref.read(dashboardControllerProvider).value;
          Story? story;
          if (dashboard?.storySections != null) {
            for (final section in dashboard!.storySections!) {
              for (final s in section.stories) {
                if (s.id == ad.targetId) {
                  story = s;
                  break;
                }
              }
              if (story != null) break;
            }
          }
          if (story != null && story.variants.isNotEmpty) {
            context.nav.pushNamed(
              Routes.getStoryVariantsRouteName(AppConstants.appServiceName),
              arguments: story,
            );
          }
        }
        break;
      case 'web':
        if (ad.targetUrl != null && ad.targetUrl!.isNotEmpty) {
          launchUrlString(ad.targetUrl!);
        }
        break;
    }
  }
}
