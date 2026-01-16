import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/variant_selection_controller.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/config/theme.dart';

class VariantSelectionLayout extends ConsumerStatefulWidget {
  final int parentProductId;
  final int selectedVariantId;

  const VariantSelectionLayout({
    super.key,
    required this.parentProductId,
    required this.selectedVariantId,
  });

  @override
  ConsumerState<VariantSelectionLayout> createState() =>
      _VariantSelectionLayoutState();
}

class _VariantSelectionLayoutState
    extends ConsumerState<VariantSelectionLayout> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _variantKeys = {};
  bool _hasScrolled = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSelectedVariant() {
    if (_hasScrolled) return;

    final selectedKey = _variantKeys[widget.selectedVariantId];
    if (selectedKey != null) {
      // Use a delay to ensure all items are rendered
      Timer(const Duration(milliseconds: 500), () {
        if (mounted && selectedKey.currentContext != null) {
          try {
            Scrollable.ensureVisible(
              selectedKey.currentContext!,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOut,
              alignment: 0.5, // Attempt to center the item
              alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
            );
            _hasScrolled = true;
          } catch (e) {
            debugPrint('Error scrolling to variant: $e');
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode();
    final asyncData =
        ref.watch(variantSelectionControllerProvider(widget.parentProductId));

    String title = '';
    if (asyncData.hasValue && asyncData.value != null) {
      title = asyncData.value!.product.name;
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      extendBodyBehindAppBar: true,
      appBar: mainAppbar(
        context,
        title: title,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingCircleColor:
            isDark ? Colors.black54 : Colors.white, // Visible on image
        showCart: false,
      ),
      body: Stack(
        children: [
          asyncData.when(
            data: (data) {
              // Create keys for all variants
              for (var variant in data.variants) {
                if (!_variantKeys.containsKey(variant.id)) {
                  _variantKeys[variant.id] = GlobalKey();
                }
              }

              // Trigger auto-scroll after build
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToSelectedVariant();
              });

              return SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Parent Product Thumbnail (Square, full width)
                    AspectRatio(
                      aspectRatio: 1.0,
                      child: Container(
                        width: double.infinity,
                        color: isDark ? Colors.grey[900] : Colors.grey[100],
                        child: (data.product.thumbnail != null &&
                                data.product.thumbnail!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: data.product.thumbnail!,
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
                              )
                            : Center(
                                child: Icon(
                                  Icons.image,
                                  size: 80.sp,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Product Name & Description
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.product.name,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (data.product.shortDescription != null &&
                              data.product.shortDescription!.isNotEmpty) ...[
                            SizedBox(height: 8.h),
                            Text(
                              data.product.shortDescription!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                          if (data.product.description != null &&
                              data.product.description!.isNotEmpty) ...[
                            SizedBox(height: 12.h),
                            Text(
                              'About this product',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            _ExpandableDescriptionWidget(
                              text: data.product.description!,
                              isDark: isDark,
                            ),
                          ],
                        ],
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

                    // Variants List
                    ...data.variants.map((variant) {
                      final isSelected = variant.id == widget.selectedVariantId;
                      return Container(
                        key: _variantKeys[variant.id],
                        decoration: isSelected
                            ? BoxDecoration(
                                border: Border.all(
                                  color: EcommerceAppColor.primary,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              )
                            : null,
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        child: ListProductCard(
                          variant: variant,
                          margin: EdgeInsets.zero,
                          onTap: () {
                            context.nav.pushNamed(
                              Routes.getProductDetailsRouteName(
                                  AppConstants.appServiceName),
                              arguments: variant.id,
                            );
                          },
                        ),
                      );
                    }),

                    SizedBox(height: 24.h),

                    // Similar Products Section
                    if (data.similarProducts.isNotEmpty) ...[
                      Container(
                        color: isDark
                            ? colors(context).dark
                            : colors(context).light,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 16.h),
                              child: Text(
                                S.of(context).similarProducts,
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 295.h,
                              child: ListView.builder(
                                padding: EdgeInsets.only(left: 16.w),
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemCount: data.similarProducts.length,
                                itemBuilder: (context, index) {
                                  final variant = data.similarProducts[index];
                                  return PopularProductCard(
                                    variant: variant,
                                    margin: EdgeInsets.only(
                                        right: 16.w, bottom: 16.h),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.2),
                                        spreadRadius: 2,
                                        blurRadius: 4,
                                        offset: Offset(0, 0),
                                      ),
                                    ],
                                    onTap: () {
                                      context.nav.popAndPushNamed(
                                        Routes
                                            .getVariantSelectionWithScrollRouteName(
                                                AppConstants.appServiceName),
                                        arguments: [
                                          variant.productId,
                                          variant.id
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16.h),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: 100.h), // Bottom padding
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 64.sp, color: Colors.red[400]),
                  SizedBox(height: 16.h),
                  Text(
                    'Failed to load variants',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(variantSelectionControllerProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),

          // Cart Bubble Widget
          const CartBubbleWidget(),
        ],
      ),
    );
  }
}

class _ExpandableDescriptionWidget extends StatefulWidget {
  final String text;
  final bool isDark;

  const _ExpandableDescriptionWidget({
    required this.text,
    required this.isDark,
  });

  @override
  State<_ExpandableDescriptionWidget> createState() =>
      _ExpandableDescriptionWidgetState();
}

class _ExpandableDescriptionWidgetState
    extends State<_ExpandableDescriptionWidget> {
  bool _isExpanded = false;
  bool _showReadMore = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkTextOverflow();
    });
  }

  @override
  void didUpdateWidget(covariant _ExpandableDescriptionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkTextOverflow();
      });
    }
  }

  void _checkTextOverflow() {
    final span = TextSpan(
      text: widget.text,
      style: TextStyle(fontSize: 14.sp, height: 1.5),
    );
    final tp = TextPainter(
      text: span,
      maxLines: 3,
      textDirection: TextDirection.ltr,
    );

    // Calculate width based on screen width minus padding (16.w * 2)
    final width = MediaQuery.of(context).size.width - 32.w;
    tp.layout(maxWidth: width);

    if (tp.didExceedMaxLines) {
      if (mounted) {
        setState(() {
          _showReadMore = true;
        });
      }
    } else {
      if (mounted && _showReadMore) {
        setState(() {
          _showReadMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _isExpanded ? null : 3,
          overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.sp,
            color: widget.isDark ? Colors.white70 : Colors.black54,
            height: 1.5,
          ),
        ),
        if (_showReadMore)
          GestureDetector(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                _isExpanded ? 'Read less' : 'Read more',
                style: TextStyle(
                  color: EcommerceAppColor.primary,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
