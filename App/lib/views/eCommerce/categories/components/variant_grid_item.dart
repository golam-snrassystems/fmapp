import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

/// Grid item component for displaying product variants
class VariantGridItem extends ConsumerStatefulWidget {
  final ProductVariant variant;

  const VariantGridItem({
    super.key,
    required this.variant,
  });

  @override
  ConsumerState<VariantGridItem> createState() => _VariantGridItemState();
}

class _VariantGridItemState extends ConsumerState<VariantGridItem> {
  bool _isFavorite = false;
  bool _isTogglingFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.variant.isFavorite ?? false;
  }

  Future<void> _toggleFavorite() async {
    if (_isTogglingFavorite) return;

    setState(() {
      _isTogglingFavorite = true;
    });

    try {
      await ref
          .read(productVariantServiceProvider)
          .toggleFavorite(widget.variant.id);

      setState(() {
        _isFavorite = !_isFavorite;
        _isTogglingFavorite = false;
      });
    } catch (error) {
      debugPrint('Error toggling favorite: $error');
      setState(() {
        _isTogglingFavorite = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update favorite'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _navigateToDetails() {
    // Navigate to parent product page
    GlobalFunction.navigatorKey.currentContext!.nav.pushNamed(
      Routes.getParentProductViewRouteName(AppConstants.appServiceName),
      arguments: widget.variant.productId,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final hasDiscount = (widget.variant.discountPrice ?? 0) > 0;
    final displayPrice =
        hasDiscount ? widget.variant.discountPrice : widget.variant.price;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _navigateToDetails,
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image with Favorite Button
                Stack(
                  children: [
                    Container(
                      height: 140.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.grey[800]
                            : EcommerceAppColor.offWhite,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12.r),
                          topRight: Radius.circular(12.r),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(12.r),
                          topRight: Radius.circular(12.r),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: widget.variant.thumbnail ?? '',
                          fit: BoxFit.cover,
                          memCacheWidth: 600,
                          memCacheHeight: 600,
                          placeholder: (context, url) => Container(
                            color: isDark ? Colors.grey[800] : Colors.grey[100],
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: isDark ? Colors.grey[800] : Colors.grey[100],
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey[400],
                              size: 32.sp,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Favorite Button
                    Positioned(
                      top: 8.h,
                      right: 8.w,
                      child: GestureDetector(
                        onTap: _toggleFavorite,
                        child: Container(
                          padding: EdgeInsets.all(6.r),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: _isTogglingFavorite
                              ? SizedBox(
                                  width: 14.w,
                                  height: 14.h,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: EcommerceAppColor.primary,
                                  ),
                                )
                              : Icon(
                                  _isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 16.sp,
                                  color: _isFavorite
                                      ? Colors.red
                                      : Colors.grey[600],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Product Details
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(8.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name
                        Text(
                          widget.variant.displayName ??
                              widget.variant.name ??
                              '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.black,
                            height: 1.35,
                            letterSpacing: -0.2,
                          ),
                        ),

                        SizedBox(height: 4.h),

                        // Rating removed per user request

                        const Spacer(),

                        // Price
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (hasDiscount) ...[
                              Text(
                                GlobalFunction.price(
                                    ref: ref,
                                    price: widget.variant.price
                                        .toStringAsFixed(2)),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: isDark ? Colors.white54 : Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              SizedBox(height: 2.h),
                            ],
                            Text(
                              GlobalFunction.price(
                                  ref: ref,
                                  price: displayPrice.toStringAsFixed(2)),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w800,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasDiscount)
          Positioned(
            top: -4.h,
            left: -4.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50.r),
                color: EcommerceAppColor.red,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '${widget.variant.discountRate.toStringAsFixed(0)}% OFF',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
