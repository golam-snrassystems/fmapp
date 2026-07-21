import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/informational_tab.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

class InformationalDetailsView extends ConsumerWidget {

  final InformationalTab tab;

  const InformationalDetailsView({
    super.key,
    required this.tab,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = tab.sections ?? [];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            top: true,
            child: CustomScrollView(
              slivers: [
                // Sections List
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final section = sections[index];
                      return _buildSection(context, ref, section);
                    },
                    childCount: sections.length,
                  ),
                ),

                // Bottom padding
                SliverToBoxAdapter(
                  child: Gap(MediaQuery.of(context).padding.bottom + 20.h),
                ),
              ],
            ),
          ),

          // Floating Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
}

  Widget _buildSection(BuildContext context, WidgetRef ref, InformationalSection section) {
    // If it's a photoshop slide, render it edge-to-edge
    if (section.templateType == 'photoshop_slide') {
      return GestureDetector(
        onTap: () => _handleAction(context, ref, section.actionType, section.actionId),
        child: CachedNetworkImage(
          imageUrl: section.image ?? '',
          width: double.infinity,
          height: section.sectionHeight > 0 ? section.sectionHeight.h : null,
          fit: section.sectionHeight > 0 ? BoxFit.cover : BoxFit.fitWidth,
          placeholder: (context, url) => Container(
            height: section.sectionHeight > 0 ? section.sectionHeight.h : 200.h,
            width: double.infinity,
            color: Colors.grey.withValues(alpha: 0.05),
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) => const SizedBox.shrink(),
        ),
      );
    }

    // Grid Layout
    if (section.templateType == 'grid') {
      return Container(
        padding: EdgeInsets.only(
          top: section.paddingTop.h,
          bottom: section.paddingBottom.h,
          left: section.paddingLeft.w,
          right: section.paddingRight.w,
        ),
        child: LayoutBuilder(builder: (context, constraints) {
          final double itemWidth = (constraints.maxWidth - (section.itemsPerRow - 1) * section.itemGap.w) / section.itemsPerRow;
          return Wrap(
            spacing: section.itemGap.w,
            runSpacing: section.itemGap.h,
            children: section.items.map((item) {
              return SizedBox(
                width: itemWidth,
                child: _buildItem(context, ref, item, section.templateType, section.sectionHeight),
              );
            }).toList(),
          );
        }),
      );
    }

    // Horizontal Scroll Layout
    if (section.templateType == 'scrollable') {
      // For scrollable, we need a height. If 0, use a default 200.
      final double scrollHeight = section.sectionHeight > 0 ? section.sectionHeight.h : 200.h;
      return Container(
        height: scrollHeight,
        padding: EdgeInsets.only(
          top: section.paddingTop.h,
          bottom: section.paddingBottom.h,
        ),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: section.paddingLeft.w),
          itemCount: section.items.length,
          separatorBuilder: (context, index) => Gap(section.itemGap.w),
          itemBuilder: (context, index) {
            final item = section.items[index];
            return _buildItem(context, ref, item, section.templateType, section.sectionHeight > 0 ? section.sectionHeight : 200);
          },
        ),
      );
    }

    // Product List (Horizontal Scroll)
    if (section.templateType == 'product_list') {
      final validItems = section.items.where((item) => item.product != null).toList();
      if (validItems.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 310.h, // Fixed height for PopularProductCard consistency
            padding: EdgeInsets.only(
              top: (section.paddingTop.h == 0) ? 10.h : section.paddingTop.h,
              bottom: (section.paddingBottom.h == 0) ? 10.h : section.paddingBottom.h,
            ),
            child: ListView.separated(
              clipBehavior: Clip.none,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: section.paddingLeft.w),
              itemCount: validItems.length,
              separatorBuilder: (context, index) => Gap(section.itemGap.w),
              itemBuilder: (context, index) {
                final item = validItems[index];
                return PopularProductCard(
                  variant: item.product!,
                  onTap: () => _handleItemAction(context, ref, item),
                  width: 170.w,
                  paddingRight: 0,
                );
              },
            ),
          ),
        ],
      );
    }

    // Default banner with padding
    return Container(
      padding: EdgeInsets.only(
        top: section.paddingTop.h,
        bottom: section.paddingBottom.h,
        left: section.paddingLeft.w,
        right: section.paddingRight.w,
      ),
      child: GestureDetector(
        onTap: () => _handleAction(context, ref, section.actionType, section.actionId),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: CachedNetworkImage(
            imageUrl: section.image ?? '',
            width: double.infinity,
            height: section.sectionHeight > 0 ? section.sectionHeight.h : null,
            fit: section.sectionHeight > 0 ? BoxFit.cover : BoxFit.cover,
            placeholder: (context, url) => Container(
              height: section.sectionHeight > 0 ? section.sectionHeight.h : 150.h,
              width: double.infinity,
              color: Colors.grey.withValues(alpha: 0.1),
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, WidgetRef ref, InformationalSectionItem item, String templateType, int height) {
    // If height is 0, use a default 100 for grid/scroll items to ensure visibility
    final double effectiveHeight = height > 0 ? height.h : 100.h;
    
    return GestureDetector(
      onTap: () => _handleItemAction(context, ref, item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: CachedNetworkImage(
          imageUrl: item.image ?? '',
          height: effectiveHeight,
          fit: templateType == 'scrollable' ? BoxFit.fitHeight : BoxFit.cover,
          placeholder: (context, url) => Container(
            height: effectiveHeight,
            width: templateType == 'scrollable' ? 100.w : double.infinity,
            color: Colors.grey.withValues(alpha: 0.05),
          ),
          errorWidget: (context, url, error) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  void _handleItemAction(BuildContext context, WidgetRef ref, InformationalSectionItem item) {
    // 1. Check for custom product collection list
    if (item.actionType == 'custom_product_list' && item.products != null) {
      final products = item.products!;
      
      // SMART REDIRECTION: Deduplicate by productId and if only 1 unique product remains, redirect directly to it
      final uniqueProducts = <int, dynamic>{};
      for (var p in products) {
        uniqueProducts[p.productId] = p;
      }

      if (uniqueProducts.length == 1) {
        debugPrint('Smart Redirection: Only 1 unique product in collection, going to details.');
        _handleAction(context, ref, 'product', uniqueProducts.values.first.productId.toString());
        return;
      }

      // Otherwise, navigate to the products list view showing this specific collection
      // IMPORTANT: We pass these as productIds (8th arg), NOT variantIds (7th arg)
      // to avoid ID collision between products and variants in the backend.
      final ids = products.map((v) => v.productId).toList();
      debugPrint('Collection Redirection: Opening grid with ${ids.length} products.');
      
      context.nav.pushNamed(
        Routes.getCustomCollectionViewRouteName(AppConstants.appServiceName),
        arguments: [
          'Collection', // title
          null, // variantIds 
          ids,  // productIds
        ],
      );
      return;
    }

    // Default: Fallback to standard action handling
    _handleAction(context, ref, item.actionType, item.actionId);
  }

  void _handleAction(BuildContext context, WidgetRef ref, String? actionType, String? actionId) {
    if (actionType == null || actionId == null || actionId.isEmpty) return;

    // Handle External URL
    if (actionType == 'url') {
      try {
        final Uri url = Uri.parse(actionId);
        launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (e) {
        debugPrint('Invalid URL: $actionId');
      }
      return;
    }

    final int? targetId = int.tryParse(actionId);
    if (targetId == null) return;

    final dashboardData = ref.read(dashboardControllerProvider).value;

    switch (actionType) {
      case 'category':
        context.nav.pushNamed(
          Routes.getProductsViewRouteName(AppConstants.appServiceName),
          arguments: [
            targetId, // categoryId
            'Category', // categoryName
            null, // sortType
            null, // subCategoryId
            null, // shopName
            [], // subCategories
            <int>[], // variantIds
          ],
        );
        break;
      case 'product':
        context.nav.pushNamed(
          Routes.getParentProductViewRouteName(AppConstants.appServiceName),
          arguments: targetId,
        );
        break;
      case 'blog':
        context.nav.pushNamed(
          Routes.blogDetails,
          arguments: targetId,
        );
        break;
      case 'flash_sale':
        context.nav.pushNamed(
          Routes.flashSaleDetails,
          arguments: [targetId, 'Flash Sale'],
        );
        break;
      case 'special_category':
        final specialCategory = dashboardData?.specialCategories?.firstWhere(
          (sc) => sc.id == targetId,
          orElse: () => SpecialCategory(id: targetId, title: 'Special Category', variants: []),
        );
        context.nav.pushNamed(
          Routes.getSpecialCategoryViewAllRouteName(AppConstants.appServiceName),
          arguments: specialCategory,
        );
        break;
      case 'story':
        Story? story;
        if (dashboardData?.storySections != null) {
          for (final section in dashboardData!.storySections!) {
            final found = section.stories.firstWhere(
              (s) => s.id == targetId,
              orElse: () => Story(id: -1, title: '', position: 0, variants: []),
            );
            if (found.id != -1) {
              story = found;
              break;
            }
          }
        }
        if (story != null) {
          context.nav.pushNamed(
            Routes.getStoryVariantsRouteName(AppConstants.appServiceName),
            arguments: story,
          );
        }
        break;
    }
  }

  void _handleActionDirect(BuildContext context, String? type, String? id) {
    // legacy helper or for one-off calls if needed, 
    // but we use the one with ref mostly now.
  }
}
