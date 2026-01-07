import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

/// Simplified parent product page for variant selection
/// Shows product info and variants without prices, reviews, or add-to-cart
class ParentProductLayout extends ConsumerWidget {
  final int productId;

  const ParentProductLayout({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    final asyncValue = ref.watch(parentProductControllerProvider(productId));

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: mainAppbar(context, title: 'Select Variant'),
      body: asyncValue.when(
        data: (productDetails) {
          final product = productDetails.product;
          
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Carousel
                _buildImageCarousel(product.thumbnails, isDark),

                SizedBox(height: 16.h),

                // Product Name
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),

                SizedBox(height: 8.h),

                // Product Description (if available)
                if (product.shortDescription != null &&
                    product.shortDescription!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      product.shortDescription!,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: isDark ? Colors.white70 : Colors.black54,
                        height: 1.5,
                      ),
                    ),
                  ),

                SizedBox(height: 24.h),

                // Divider
                Divider(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  thickness: 1,
                ),

                SizedBox(height: 16.h),

                // Variants Section Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    'Available Variants',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Variants Grid (showing colors and sizes)
                if (product.colors.isNotEmpty)
                  _buildColorVariants(product.colors, productId, isDark),

                if (product.productSizeList.isNotEmpty)
                  _buildSizeVariants(product.productSizeList, productId, isDark),

                SizedBox(height: 24.h),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64.sp,
                color: Colors.red[400],
              ),
              SizedBox(height: 16.h),
              Text(
                'Failed to load product',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () {
                  ref.read(parentProductControllerProvider(productId).notifier)
                      .fetchParentProduct(productId);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageCarousel(List thumbnails, bool isDark) {
    if (thumbnails.isEmpty) {
      return Container(
        height: 300.h,
        color: isDark ? Colors.grey[850] : EcommerceAppColor.offWhite,
        child: Icon(
          Icons.image_not_supported,
          size: 64.sp,
          color: Colors.grey[400],
        ),
      );
    }

    return SizedBox(
      height: 300.h,
      child: PageView.builder(
        itemCount: thumbnails.length,
        itemBuilder: (context, index) {
          return Container(
            color: isDark ? Colors.grey[850] : EcommerceAppColor.offWhite,
            child: CachedNetworkImage(
              imageUrl: thumbnails[index].thumbnail ?? '',
              fit: BoxFit.contain,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.image_not_supported,
                size: 64.sp,
                color: Colors.grey[400],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorVariants(List colors, int productId, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Colors',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: colors.map((color) {
              return _buildVariantCard(
                color.name,
                null,
                color.id,
                productId,
                isDark,
              );
            }).toList(),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildSizeVariants(List sizes, int productId, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sizes',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 12.h,
            children: sizes.map((size) {
              return _buildVariantCard(
                size.name,
                null,
                size.id,
                productId,
                isDark,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantCard(
    String name,
    String? thumbnail,
    int variantId,
    int productId,
    bool isDark,
  ) {
    return InkWell(
      onTap: () {
        // Navigate to variant details page
        // Here we use the variant ID to navigate to the actual product variant details
        GlobalFunction.navigatorKey.currentContext!.nav.pushNamed(
          Routes.getProductDetailsRouteName(AppConstants.appServiceName),
          arguments: variantId,
        );
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (thumbnail != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: CachedNetworkImage(
                  imageUrl: thumbnail,
                  width: 40.w,
                  height: 40.h,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    child: Icon(
                      Icons.image,
                      size: 20.sp,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
            ],
            Text(
              name,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              Icons.arrow_forward_ios,
              size: 14.sp,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ],
        ),
      ),
    );
  }
}
