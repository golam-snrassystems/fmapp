import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/products/components/similar_products_widget.dart';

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

    String title = '';
    if (asyncValue.hasValue && asyncValue.value != null) {
      title = asyncValue.value!.product.name;
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      extendBodyBehindAppBar: true,
      appBar: mainAppbar(
        context,
        title: title,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingCircleColor: isDark ? Colors.black54 : Colors.white,
        showCart: false,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          asyncValue.when(
            data: (productDetails) {
              final product = productDetails.product;

              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Parent Product Thumbnail (Square, full width)
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      width: double.infinity,
                      color: isDark ? Colors.grey[900] : Colors.grey[100],
                      child: product.thumbnails.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.image,
                                size: 80.sp,
                                color: Colors.grey,
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: product.thumbnails[0].thumbnail ?? '',
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 80.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                    ),
                  ),

                  SizedBox(height: 24.h),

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

                  // Variant Cards
                  if (product.colors.isNotEmpty)
                    _buildColorVariants(product.colors, productId, isDark),

                  if (product.productSizeList.isNotEmpty)
                    _buildSizeVariants(
                        product.productSizeList, productId, isDark),

                  SizedBox(height: 16.h),

                  SimilarProductsWidget(productDetails: productDetails),

                  SizedBox(height: 100.h), // Bottom padding for navbar
                ],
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
                      ref
                          .read(parentProductControllerProvider(productId)
                              .notifier)
                          .fetchParentProduct(productId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          const CartBubbleWidget(),
        ],
      ),
    );
  }

  Widget _buildSquareProductImage(List thumbnails, bool isDark) {
    // Debug logging
    debugPrint('🖼️ Building square image');
    debugPrint('🖼️ Thumbnails list: $thumbnails');
    debugPrint('🖼️ Thumbnails length: ${thumbnails.length}');

    // Get the first thumbnail or show placeholder
    String imageUrl = '';
    if (thumbnails.isNotEmpty) {
      final firstThumb = thumbnails[0];
      debugPrint('🖼️ First thumbnail object: $firstThumb');
      debugPrint('🖼️ First thumbnail type: ${firstThumb.runtimeType}');

      // Try different possible field names
      try {
        if (firstThumb is Map) {
          debugPrint('🖼️ Thumbnail is Map');
          imageUrl = firstThumb['thumbnail_url']?.toString() ??
              firstThumb['thumbnailUrl']?.toString() ??
              firstThumb['thumbnail']?.toString() ??
              firstThumb['url']?.toString() ??
              '';
        } else {
          debugPrint('🖼️ Thumbnail is Object');
          // Try accessing as object property
          try {
            imageUrl = (firstThumb.thumbnailUrl ?? '').toString();
            debugPrint('🖼️ Got thumbnailUrl: $imageUrl');
          } catch (e) {
            debugPrint('🖼️ thumbnailUrl failed, trying thumbnail');
            imageUrl = (firstThumb.thumbnail ?? '').toString();
          }
        }
      } catch (e) {
        debugPrint('⚠️ Error accessing thumbnail: $e');
      }
    }

    debugPrint('🖼️ Final imageUrl: $imageUrl');

    return AspectRatio(
      aspectRatio: 1.0, // Square aspect ratio
      child: Container(
        width: double.infinity,
        color: isDark ? Colors.grey[850] : EcommerceAppColor.offWhite,
        child: imageUrl.isEmpty
            ? Center(
                child: Icon(
                  Icons.image_not_supported,
                  size: 64.sp,
                  color: Colors.grey[400],
                ),
              )
            : CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) {
                  return Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 64.sp,
                      color: Colors.grey[400],
                    ),
                  );
                },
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
