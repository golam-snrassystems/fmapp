import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart' as dash;
import 'package:fishmongers/models/eCommerce/dashboard/scrolling_section.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/components/ecommerce/lazy_image_loader.dart';

class ScrollingSectionsWidget extends ConsumerWidget {
  final dash.Dashboard dashboardData;
  final ScrollingSection section;
  final Color? backgroundColor;

  const ScrollingSectionsWidget({
    super.key,
    required this.dashboardData,
    required this.section,
    this.backgroundColor,
  });

  void _handleItemClick(BuildContext context, ScrollingSectionItem item) {
    if (!item.isClickable) return;

    if (item.targetPage == null || item.targetPageId == null) return;

    final targetPageId = int.tryParse(item.targetPageId!) ?? 0;

    switch (item.targetPage) {
      case 'category':
        context.nav.pushNamed(
          Routes.getProductsViewRouteName(AppConstants.appServiceName),
          arguments: [
            targetPageId,
            'Category',
            null,
            null,
            null,
            [],
            <int>[],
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
        final specialCategory = dashboardData.specialCategories?.cast<dash.SpecialCategory?>().firstWhere(
              (sc) => sc?.id == targetPageId,
              orElse: () => null,
            );
        if (specialCategory != null) {
          context.nav.pushNamed(
            Routes.getSpecialCategoryViewAllRouteName(AppConstants.appServiceName),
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
        dash.Story? story;
        if (dashboardData.storySections != null) {
          for (final sSection in dashboardData.storySections!) {
            final found = sSection.stories.cast<dash.Story?>().firstWhere(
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
  Widget build(BuildContext context, WidgetRef ref) {
    if (section.items.isEmpty) return const SizedBox.shrink();

    final sectionColor = backgroundColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white);

    return Container(
      color: sectionColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              section.title,
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: CarouselSlider.builder(
              itemCount: section.items.length,
              itemBuilder: (context, index, realIndex) {
                final item = section.items[index];

                return GestureDetector(
                  onTap: () => _handleItemClick(context, item),
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: LazyImageLoader(
                        imageUrl: item.image,
                        size: ImageSize.medium,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                  ),
                );
              },
              options: CarouselOptions(
                height: section.height.toDouble().h,
                viewportFraction: 0.9,
                autoPlay: true,
                autoPlayInterval: const Duration(seconds: 4),
                enlargeCenterPage: false,
                enableInfiniteScroll: true,
                padEnds: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
