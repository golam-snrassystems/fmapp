import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_page_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';

/// Category section component that displays a category header and its variants in an expandable dropdown
class CategorySection extends ConsumerStatefulWidget {
  final Category category;

  const CategorySection({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends ConsumerState<CategorySection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final controller = ref.watch(categoryPageControllerProvider.notifier);
    final state = ref.watch(categoryPageControllerProvider);

    final isLoading = controller.isCategoryLoading(widget.category.id);
    final error = controller.getCategoryError(widget.category.id);
    final allVariants = controller.getCategoryVariants(widget.category.id);

    // Show top 4 variants when collapsed.
    // When expanded, show 6 random variants as per user request.
    List? variants;
    if (allVariants != null) {
      if (!_isExpanded) {
        variants = allVariants.take(4).toList();
      } else {
        // Show max 6 random products
        final shuffled = List.from(allVariants)..shuffle();
        variants = shuffled.take(6).toList();
      }
    }

    final hasMoreVariants = allVariants != null && allVariants.length > 4;

    return Container(
      margin: EdgeInsets.only(bottom: 8.h, left: 16.w, right: 16.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Header (clickable to expand/collapse)
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  // Category Icon/Thumbnail (Clickable - navigates to category products)
                  GestureDetector(
                    onTap: () {
                      context.nav.pushNamed(
                        Routes.getProductsViewRouteName(
                            AppConstants.appServiceName),
                        arguments: [
                          widget.category.id,
                          widget.category.name,
                          null, // sortType
                          null, // subCategoryId
                          null, // shopName
                          widget.category.subCategories,
                        ],
                      );
                    },
                    child: Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: widget.category.thumbnail.isNotEmpty
                            ? Image.network(
                                widget.category.thumbnail,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.category,
                                    color: Colors.grey[400],
                                    size: 32.sp,
                                  );
                                },
                              )
                            : Icon(
                                Icons.category,
                                color: Colors.grey[400],
                                size: 32.sp,
                              ),
                      ),
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // Category Name & Description
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.category.name,
                            style: TextStyle(
                              fontSize: 19.sp,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (widget.category.description != null &&
                              widget.category.description!.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              widget.category.description!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // Expand/Collapse Icon
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isDark ? Colors.white70 : Colors.black54,
                    size: 24.sp,
                  ),
                ],
              ),
            ),
          ),

          // Divider (only show if expanded or has content)
          if (_isExpanded && variants != null && variants.isNotEmpty)
            Divider(
              height: 1,
              thickness: 1,
              color: isDark ? Colors.grey[800] : Colors.grey[200],
            ),

          // Variants Grid or Loading/Error/Empty State (only show when expanded)
          if (_isExpanded)
            if (isLoading)
              _buildLoadingState()
            else if (error != null)
              _buildErrorState(error, controller)
            else if (variants == null || variants.isEmpty)
              _buildEmptyState()
            else
              Column(
                children: [
                  _buildVariantsGrid(variants),
                  if (hasMoreVariants && !_isExpanded)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: TextButton(
                        onPressed: () => setState(() => _isExpanded = true),
                        child: Text('Show all ${allVariants.length} items'),
                      ),
                    ),
                  if (allVariants != null &&
                      allVariants.length > 6 &&
                      _isExpanded)
                    Padding(
                      padding: EdgeInsets.only(top: 0, bottom: 16.h),
                      child: TextButton(
                        onPressed: () {
                          context.nav.pushNamed(
                            Routes.getProductsViewRouteName(
                                AppConstants.appServiceName),
                            arguments: [
                              widget.category.id,
                              widget.category.name,
                              null, // sortType
                              null, // subCategoryId
                              null, // shopName
                              widget.category.subCategories,
                            ],
                          );
                        },
                        child: const Text('View full category'),
                      ),
                    ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 200.h,
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState(String error, CategoryPageController controller) {
    bool isDark = isDarkMode();

    return Container(
      height: 200.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[400],
            size: 48.sp,
          ),
          SizedBox(height: 12.h),
          Text(
            'Failed to load products',
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: () =>
                controller.fetchCategoryVariants(widget.category.id),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    bool isDark = isDarkMode();

    return Container(
      height: 150.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: isDark ? Colors.white38 : Colors.grey[400],
            size: 40.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            'No products available in this category',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white54 : Colors.black45,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsGrid(List variants) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h, left: 16.w, right: 16.w, bottom: 0),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          mainAxisExtent: 240.h,
        ),
        itemCount: variants.length,
        itemBuilder: (context, index) {
          return PopularProductCard(
            variant: variants[index],
            width: double.infinity,
            paddingRight: 0,
            margin: EdgeInsets.zero,
            hideCartButton: false, // Show add button for variant selection
            onTap: () {
              context.nav.pushNamed(
                Routes.getParentProductViewRouteName(
                    AppConstants.appServiceName),
                arguments: variants[index].productId,
              );
            },
          );
        },
      ),
    );
  }
}
