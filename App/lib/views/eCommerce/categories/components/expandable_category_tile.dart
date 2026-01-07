import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_products_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/categories/components/parent_product_thumbnail.dart';

/// Expandable category tile that shows products when expanded
class ExpandableCategoryTile extends ConsumerWidget {
  final Category category;

  const ExpandableCategoryTile({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final controller = ref.watch(categoryProductsControllerProvider.notifier);
    final productsState = ref.watch(categoryProductsControllerProvider);
    final isExpanded = controller.isExpanded(category.id);
    final isLoading = controller.isLoading(category.id);
    final hasError = controller.hasError(category.id);
    final products = controller.getCategoryProducts(category.id);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Category Header (Always Visible)
          InkWell(
            onTap: () => controller.toggleExpansion(category.id),
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Row(
                children: [
                  // Category Thumbnail
                  Container(
                    width: 60.w,
                    height: 60.h,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : EcommerceAppColor.offWhite,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.r),
                      child: CachedNetworkImage(
                        imageUrl: category.thumbnail,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                          child: Icon(
                            Icons.category,
                            color: Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: 16.w),
                  
                  // Category Name
                  Expanded(
                    child: Text(
                      category.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  
                  // Expand/Collapse Icon
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isDark ? Colors.white70 : Colors.black54,
                    size: 24.sp,
                  ),
                ],
              ),
            ),
          ),
          
          // Expanded Content (Products)
          if (isExpanded)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(
                    height: 1,
                    color: isDark ? Colors.grey[700] : Colors.grey[200],
                  ),
                  
                  // Products Section
                  if (isLoading)
                    _buildLoadingState(isDark)
                  else if (hasError)
                    _buildErrorState(isDark, controller)
                  else if (products != null && products.isNotEmpty)
                    _buildProductsList(products, isDark)
                  else
                    _buildEmptyState(isDark),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Container(
      height: 150.h,
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState(bool isDark, CategoryProductsController controller) {
    return Container(
      height: 150.h,
      padding: EdgeInsets.all(16.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[400],
            size: 40.sp,
          ),
          SizedBox(height: 8.h),
          Text(
            'Failed to load products',
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: () => controller.fetchCategoryProducts(category.id),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Container(
      height: 150.h,
      alignment: Alignment.center,
      child: Text(
        'No products available',
        style: TextStyle(
          color: isDark ? Colors.white70 : Colors.black54,
          fontSize: 14.sp,
        ),
      ),
    );
  }

  Widget _buildProductsList(List products, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Products',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: 12.h),
          
          // Horizontal Products List
          SizedBox(
            height: 150.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ParentProductThumbnail(
                  product: product,
                  onTap: () {
                    GlobalFunction.navigatorKey.currentContext!.nav.pushNamed(
                      Routes.getParentProductViewRouteName(
                        AppConstants.appServiceName,
                      ),
                      arguments: product.id,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
