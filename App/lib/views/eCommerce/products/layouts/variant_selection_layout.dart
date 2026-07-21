import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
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
  final int? selectedVariantId;

  const VariantSelectionLayout({
    super.key,
    required this.parentProductId,
    this.selectedVariantId,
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
                              fontSize: 24.sp, // Increased from 20.sp
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (data.product.referenceVariant != null) ...[
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                if (data.product.referenceVariant!
                                        .discountPrice >
                                    0) ...[
                                  Text(
                                    '₹${data.product.referenceVariant!.discountPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: EcommerceAppColor.orange,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    '₹${data.product.referenceVariant!.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6.w, vertical: 2.h),
                                    decoration: BoxDecoration(
                                      color: EcommerceAppColor.red,
                                      borderRadius: BorderRadius.circular(4.r),
                                    ),
                                    child: Text(
                                      '${data.product.referenceVariant!.discountRate.toStringAsFixed(0)}% OFF',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '₹${data.product.referenceVariant!.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: EcommerceAppColor.orange,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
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

                    // Tab Section with Available Variants and Recipes
                    _TabSection(
                      variants: data.variants,
                      selectedVariantId: widget.selectedVariantId,
                      variantKeys: _variantKeys,
                      isDark: isDark,
                      similarProducts: data.similarProducts,
                    ),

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
  final GlobalKey _contentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkContentHeight();
    });
  }

  @override
  void didUpdateWidget(covariant _ExpandableDescriptionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkContentHeight();
      });
    }
  }

  void _checkContentHeight() {
    // Use text length as a proxy for content size
    // If the text has more than ~200 characters or multiple line breaks, show read more
    if (mounted) {
      final hasLongContent = widget.text.length > 200 ||
          widget.text.split('\n').length > 4 ||
          widget.text.split('<br').length > 4;

      if (_showReadMore != hasLongContent) {
        setState(() {
          _showReadMore = hasLongContent;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Convert newlines to <br> tags so they display correctly in HTML
    final htmlContent = widget.text.replaceAll('\n', '<br>');

    return GestureDetector(
      onTap: _showReadMore ? () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
      } : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: ClipRect(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: _isExpanded ? double.infinity : 65.h,
              ),
              child: Html(
                key: _contentKey,
                data: htmlContent,
                style: {
                  "body": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "p": Style(
                    fontSize: FontSize(14.sp),
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                    lineHeight: LineHeight(1.5),
                    margin: Margins.only(bottom: 8.h),
                    padding: HtmlPaddings.zero,
                  ),
                  "h1": Style(
                    fontSize: FontSize(24.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 10.h, top: 10.h),
                  ),
                  "h2": Style(
                    fontSize: FontSize(20.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 8.h, top: 8.h),
                  ),
                  "h3": Style(
                    fontSize: FontSize(16.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 6.h, top: 6.h),
                  ),
                  "strong": Style(
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                  ),
                  "em": Style(
                    fontStyle: FontStyle.italic,
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                  ),
                  "u": Style(
                    textDecoration: TextDecoration.underline,
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                  ),
                  "ul": Style(
                    margin: Margins.only(bottom: 8.h, left: 20.w),
                    padding: HtmlPaddings.zero,
                  ),
                  "ol": Style(
                    margin: Margins.only(bottom: 8.h, left: 20.w),
                    padding: HtmlPaddings.zero,
                  ),
                  "li": Style(
                    fontSize: FontSize(14.sp),
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                    margin: Margins.only(bottom: 4.h),
                  ),
                },
              ),
            ),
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
              padding: EdgeInsets.only(top: 8.h),
              child: Text(
                _isExpanded ? 'Read less' : 'Read more',
                style: TextStyle(
                  color: EcommerceAppColor.orange,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
}

class _TabSection extends StatefulWidget {
  final List variants;
  final int? selectedVariantId;
  final Map<int, GlobalKey> variantKeys;
  final bool isDark;
  final List similarProducts;

  const _TabSection({
    required this.variants,
    required this.selectedVariantId,
    required this.variantKeys,
    required this.isDark,
    required this.similarProducts,
  });

  @override
  State<_TabSection> createState() => _TabSectionState();
}

class _TabSectionState extends State<_TabSection>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: widget.isDark ? Colors.grey[850] : Colors.grey[200],
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: EcommerceAppColor.orange,
              borderRadius: BorderRadius.circular(8.r),
            ),
            labelColor: Colors.white,
            unselectedLabelColor:
                widget.isDark ? Colors.white70 : Colors.black54,
            labelStyle: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(text: 'Available Variants'),
              Tab(text: 'Recipes'),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        // Tab Bar View
        SizedBox(
          height: (widget.variants.length * 140.h) + 400.h,
          child: TabBarView(
            controller: _tabController,
            children: [
              // Available Variants Tab
              Column(
                children: [
                  ...widget.variants.map((variant) {
                    final isSelected = variant.id == widget.selectedVariantId;
                    return Container(
                      key: widget.variantKeys[variant.id],
                      decoration: isSelected
                          ? BoxDecoration(
                              border: Border.all(
                                color: EcommerceAppColor.primary,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(8.r),
                            )
                          : null,
                      margin:
                          EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      child: ListProductCard(
                        variant: variant,
                        margin: EdgeInsets.zero,
                        onTap: () {
                          // Variants are not clickable in this view
                        },
                      ),
                    );
                  }),
                  SizedBox(height: 24.h),
                  // Similar Products Section
                  if (widget.similarProducts.isNotEmpty) ...[
                    Container(
                      color: widget.isDark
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
                                color: widget.isDark
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 295.h,
                            child: ListView.builder(
                              padding: EdgeInsets.only(left: 16.w),
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemCount: widget.similarProducts.length,
                              itemBuilder: (context, index) {
                                final variant = widget.similarProducts[index];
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
                                      Routes.getParentProductViewRouteName(
                                          AppConstants.appServiceName),
                                      arguments: variant.productId,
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
                ],
              ),

              // Recipes Tab
              Center(
                child: Padding(
                  padding: EdgeInsets.all(32.w),
                  child: Text(
                    'Recipes coming soon!',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: widget.isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
