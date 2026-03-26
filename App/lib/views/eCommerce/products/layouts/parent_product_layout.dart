import 'dart:async';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/views/eCommerce/recipes/components/recipe_card_item.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

/// Simplified parent product page for variant selection
/// Shows product info and variants without auto-scrolling
class ParentProductLayout extends ConsumerStatefulWidget {
  final int productId;

  const ParentProductLayout({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ParentProductLayout> createState() =>
      _ParentProductLayoutState();
}

class _ParentProductLayoutState extends ConsumerState<ParentProductLayout> {
  final PageController _imagePageController = PageController();
  int _currentImageIndex = 0;
  Timer? _timer;
  int _lastImageCount = 0;

  void _startTimer(int imageCount) {
    if (imageCount == _lastImageCount) return;
    _lastImageCount = imageCount;
    _timer?.cancel();

    if (imageCount > 1) {
      _scheduleNextScroll();
    }
  }

  void _scheduleNextScroll() {
    if (!mounted) return;
    int delaySeconds = 3;
    _timer = Timer(Duration(seconds: delaySeconds), () {
      if (_imagePageController.hasClients) {
        int currentPage = _imagePageController.page?.round() ?? 0;
        _imagePageController.animateToPage(
          currentPage + 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      _scheduleNextScroll();
    });
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final asyncValue =
        ref.watch(parentProductControllerProvider(widget.productId));

    if (asyncValue.hasValue && asyncValue.value != null) {
      // Data is available
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: mainAppbar(
        context,
        title: '',
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingCircleColor: isDark ? Colors.black54 : Colors.white,
        showCart: false,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          asyncValue.when(
            data: (parentProductResponse) {
              final product = parentProductResponse.product;
              final List<ProductVariant> variants =
                  parentProductResponse.variants;

              return SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Parent Product Images (Scrollable PageView)
                    AspectRatio(
                      aspectRatio: 1.0,
                      child: Stack(
                        children: [
                          // Get all available images
                          Builder(
                            builder: (context) {
                              final List<String> allImages = {
                                if (product.thumbnail.isNotEmpty)
                                  product.thumbnail,
                                ...product.thumbnails,
                              }.toList(); // Remove duplicates

                              // Start timer when we know how many images there are
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _startTimer(allImages.length);
                              });

                              if (allImages.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  color: isDark
                                      ? Colors.grey[900]
                                      : Colors.grey[100],
                                  child: Center(
                                    child: Icon(
                                      Icons.image,
                                      size: 80.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                );
                              }

                              return PageView.builder(
                                controller: _imagePageController,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentImageIndex =
                                        index % allImages.length;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  final actualIndex = index % allImages.length;
                                  return Container(
                                    width: double.infinity,
                                    color: isDark
                                        ? Colors.grey[900]
                                        : Colors.grey[100],
                                    child: CachedNetworkImage(
                                      imageUrl: allImages[actualIndex],
                                      fit: BoxFit.contain,
                                      placeholder: (context, url) => Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 80.sp,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          // Dot indicators
                          Builder(
                            builder: (context) {
                              final List<String> allImages = {
                                if (product.thumbnail.isNotEmpty)
                                  product.thumbnail,
                                ...product.thumbnails,
                              }.toList();

                              if (allImages.length <= 1) {
                                return SizedBox.shrink();
                              }

                              return Positioned(
                                bottom: 16.h,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:
                                      List.generate(allImages.length, (index) {
                                    return Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 4.w),
                                      width: 8.w,
                                      height: 8.h,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _currentImageIndex == index
                                            ? EcommerceAppColor.orange
                                            : Colors.white
                                                .withValues(alpha: 0.5),
                                      ),
                                    );
                                  }),
                                ),
                              );
                            },
                          ),
                        ],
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
                            product.name,
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (product.displayWeight != null &&
                              product.displayWeight!.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            Text(
                              product.displayWeight!,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                          if (product.referenceVariant != null) ...[
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                if (product.referenceVariant!.discountPrice >
                                    0) ...[
                                  Text(
                                    '₹${product.referenceVariant!.discountPrice.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: EcommerceAppColor.orange,
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    '₹${product.referenceVariant!.price.toStringAsFixed(2)}',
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
                                      '${product.referenceVariant!.discountRate.toStringAsFixed(0)}% OFF',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '₹${product.referenceVariant!.price.toStringAsFixed(2)}',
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
                          if (product.shortDescription != null &&
                              product.shortDescription!.isNotEmpty) ...[
                            SizedBox(height: 8.h),
                            Text(
                              product.shortDescription!,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                          if (product.description != null &&
                              product.description!.isNotEmpty) ...[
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
                              text: product.description!,
                              isDark: isDark,
                            ),
                          ],
                          if (product.additionalInfo != null &&
                              product.additionalInfo!.isNotEmpty) ...[
                            SizedBox(height: 24.h),
                            _AdditionalInfoWidget(
                              additionalInfo: product.additionalInfo!,
                              isDark: isDark,
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Tab Bar for Available Variants and Recipes
                    _TabSection(
                      variants: variants,
                      recipes: parentProductResponse.recipes,
                      productId: widget.productId,
                      isDark: isDark,
                      hasRecipesTab: product.hasRecipesTab,
                    ),

                    SizedBox(height: 8.h),

                    // Preference Category Sections (replaces similar products)
                    if (parentProductResponse
                        .preferenceCategoryGroups.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Left fading line
                            Expanded(
                              child: Container(
                                height: 1.5.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      EcommerceAppColor.orange
                                          .withValues(alpha: 0),
                                      EcommerceAppColor.orange,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                'You may also like',
                                style: TextStyle(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ),
                            // Right fading line
                            Expanded(
                              child: Container(
                                height: 1.5.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      EcommerceAppColor.orange,
                                      EcommerceAppColor.orange
                                          .withValues(alpha: 0),
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ...parentProductResponse.preferenceCategoryGroups
                          .expand((group) {
                        return group.categories.map<Widget>((categoryData) {
                          if (categoryData.products.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Container(
                            color: isDark
                                ? Theme.of(context).extension<AppColors>()!.dark
                                : Theme.of(context)
                                    .extension<AppColors>()!
                                    .light,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 16.w, vertical: 16.h),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        categoryData.categoryName,
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Container(
                                        height: 2.h,
                                        width: 150.w,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              EcommerceAppColor.blue,
                                              EcommerceAppColor.blue,
                                              EcommerceAppColor.blue
                                                  .withValues(alpha: 0),
                                            ],
                                            stops: const [0.0, 0.4, 1.0],
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 295.h,
                                  child: ListView.builder(
                                    padding: EdgeInsets.only(left: 16.w),
                                    scrollDirection: Axis.horizontal,
                                    shrinkWrap: true,
                                    itemCount: categoryData.products.length,
                                    itemBuilder: (context, index) {
                                      final variant =
                                          categoryData.products[index];
                                      return PopularProductCard(
                                        variant: variant,
                                        margin: EdgeInsets.only(
                                            right: 16.w, bottom: 16.h),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.2),
                                            spreadRadius: 2,
                                            blurRadius: 4,
                                            offset: Offset(0, 0),
                                          ),
                                        ],
                                        onTap: () {
                                          context.nav.popAndPushNamed(
                                            Routes
                                                .getParentProductViewRouteName(
                                                    AppConstants
                                                        .appServiceName),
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
                          );
                        });
                      }).toList(),
                    ],

                    SizedBox(height: 100.h), // Bottom padding for navbar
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
                      ref
                          .read(
                              parentProductControllerProvider(widget.productId)
                                  .notifier)
                          .fetchParentProduct(widget.productId);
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
    // (Same approach as product_details_and_review.dart)
    final htmlContent = widget.text.replaceAll('\n', '<br>');

    return Column(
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
                    fontSize: FontSize(14.sp),
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                    lineHeight: LineHeight(1.2),
                  ),
                  "p": Style(
                    fontSize: FontSize(14.sp),
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                    lineHeight: LineHeight(1.2),
                    margin: Margins.only(bottom: 4.h),
                    padding: HtmlPaddings.zero,
                  ),
                  "br": Style(
                    display: Display.block,
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "h1": Style(
                    fontSize: FontSize(24.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 6.h, top: 6.h),
                  ),
                  "h2": Style(
                    fontSize: FontSize(20.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 6.h, top: 6.h),
                  ),
                  "h3": Style(
                    fontSize: FontSize(16.sp),
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    margin: Margins.only(bottom: 4.h, top: 4.h),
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
                    margin: Margins.only(bottom: 4.h, left: 16.w),
                    padding: HtmlPaddings.zero,
                  ),
                  "ol": Style(
                    margin: Margins.only(bottom: 4.h, left: 16.w),
                    padding: HtmlPaddings.zero,
                  ),
                  "li": Style(
                    fontSize: FontSize(14.sp),
                    color: widget.isDark ? Colors.white70 : Colors.black54,
                    margin: Margins.only(bottom: 2.h),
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
    );
  }
}

class _TabSection extends StatefulWidget {
  final List variants;
  final List recipes;
  final int productId;
  final bool isDark;
  final bool hasRecipesTab;

  const _TabSection({
    required this.variants,
    required this.recipes,
    required this.productId,
    required this.isDark,
    required this.hasRecipesTab,
  });

  @override
  State<_TabSection> createState() => _TabSectionState();
}

class _TabSectionState extends State<_TabSection>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: widget.hasRecipesTab ? 2 : 1, vsync: this);
    _tabController.addListener(_handleTabSelection);
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging ||
        _tabController.index != _currentIndex) {
      if (mounted) {
        setState(() {
          _currentIndex = _tabController.index;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  double _calculateHeight() {
    if (_currentIndex == 0) {
      // Variants Tab Height
      // ListProductCard height is MediaQuery.of(context).size.height / 6.5
      // Margin in parent layout is 8.h top and bottom = 16.h
      final double cardHeight = MediaQuery.of(context).size.height / 6.5;
      final double totalItemHeight = cardHeight + 16.h;
      return (widget.variants.length * totalItemHeight) + 10.h;
    } else {
      // Recipes Tab Height
      if (widget.recipes.isEmpty) {
        return 100.h; // Default height for "No recipes" message
      }
      // _RecipeCard is 180.h image + 16.h bottom margin
      return (widget.recipes.length * 196.h) + 10.h;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[850] : Colors.grey[200],
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: EcommerceAppColor.orange,
                borderRadius: BorderRadius.circular(8.r),
              ),
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor:
                  widget.isDark ? Colors.white70 : Colors.black54,
              labelStyle: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w500,
              ),
              labelPadding: EdgeInsets.zero,
              indicatorPadding: EdgeInsets.zero,
              padding: EdgeInsets.all(4.w),
              tabs: [
                const Tab(text: 'Available Variants'),
                if (widget.hasRecipesTab) const Tab(text: 'Recipes'),
              ],
            ),
          ),
        ),

        SizedBox(height: 16.h),

        // Tab Bar View - Dynamic height based on content
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: _calculateHeight(),
          child: TabBarView(
            controller: _tabController,
            physics:
                const NeverScrollableScrollPhysics(), // Important to prevent inner scrolling conflict
            children: [
              // Available Variants Tab
              SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  children: [
                    ...widget.variants.map((variant) {
                      return Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 8.h),
                        child: ListProductCard(
                          variant: variant,
                          margin: EdgeInsets.zero,
                          onTap:
                              null, // Make card unclickable, only add button works
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // Recipes Tab
              if (widget.hasRecipesTab)
                widget.recipes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(32.w),
                          child: Text(
                            'No recipes available yet',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: widget.isDark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Column(
                            children: widget.recipes.map((recipe) {
                              return RecipeCardItem(
                                recipe: recipe,
                                isDark: widget.isDark,
                              );
                            }).toList(),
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

class _AdditionalInfoWidget extends StatelessWidget {
  final Map<String, dynamic> additionalInfo;
  final bool isDark;

  const _AdditionalInfoWidget({
    super.key,
    required this.additionalInfo,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (additionalInfo.isEmpty) return SizedBox.shrink();

    String title = 'Nutrition Information';
    List<Map<String, String>> nutrients = [];

    // Parse title if available
    if (additionalInfo.containsKey('title') &&
        additionalInfo['title'] is String) {
      title = additionalInfo['title'];
    }

    // Check for 'items' key (confirmed from debug output)
    if (additionalInfo.containsKey('items')) {
      dynamic itemsValue = additionalInfo['items'];
      List<dynamic>? list;

      if (itemsValue is String && itemsValue.trim().startsWith('[')) {
        try {
          list = json.decode(itemsValue);
        } catch (e) {
          debugPrint('Error decoding additional info items: $e');
        }
      } else if (itemsValue is List) {
        list = itemsValue;
      }

      if (list != null) {
        for (var item in list) {
          if (item is Map) {
            final name = item['name']?.toString();
            final value = item['value']?.toString();
            if (name != null &&
                name.isNotEmpty &&
                value != null &&
                value.isNotEmpty) {
              nutrients.add({
                'label': name,
                'value': value,
              });
            }
          }
        }
      }
    }

    // Fallback: If no structured data found, use valid entries from the map itself
    if (nutrients.isEmpty) {
      additionalInfo.forEach((key, value) {
        // Skip metadata keys or complex values
        if (key == 'title' ||
            key == 'items' &&
                (value is List ||
                    (value is String && value.trim().startsWith('[')))) {
          return;
        }

        if (value is String || value is num) {
          nutrients.add({
            'label': key,
            'value': value.toString(),
          });
        }
      });
    }

    if (nutrients.isEmpty) return SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[50],
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.center, // Center title too? No, keep left
        children: [
          Align(
            alignment: Alignment.center,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Builder(
            builder: (context) {
              List<Widget> rows = [];
              int i = 0;
              bool isThree = true; // Start with 3 items

              while (i < nutrients.length) {
                int count = isThree ? 3 : 2;
                // Ensure we don't go out of bounds
                int end = (i + count < nutrients.length)
                    ? i + count
                    : nutrients.length;

                List<Map<String, String>> chunk = nutrients.sublist(i, end);

                if (chunk.isNotEmpty) {
                  rows.add(
                    Padding(
                      padding: EdgeInsets.only(bottom: 20.h),
                      child: Row(
                        // Use spaceBetween for 3 items to maximize gap (push to edges)
                        // Use spaceEvenly for 2 items to center them with good spacing
                        mainAxisAlignment: chunk.length == 3
                            ? MainAxisAlignment.spaceBetween
                            : MainAxisAlignment.spaceEvenly,
                        children: chunk.map((entry) {
                          return _NutrientCircle(
                            label: entry['label']!,
                            value: entry['value']!,
                            isDark: isDark,
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }

                i += count;
                isThree = !isThree; // Toggle between 3 and 2
              }

              return Column(
                children: rows,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NutrientCircle extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _NutrientCircle({
    super.key,
    required this.label,
    required this.value,
    required this.isDark,
  });

  double _calculateProgress(String val, String label) {
    // 1. Try to parse percentage directly
    if (val.contains('%')) {
      final percentMatch = RegExp(r'([\d\.]+)\s*%').firstMatch(val);
      if (percentMatch != null) {
        final p = double.tryParse(percentMatch.group(1) ?? '');
        if (p != null) return (p / 100).clamp(0.0, 1.0);
      }
    }

    // 2. Try to parse number and map to Standard Daily Values (Approximate)
    // Reference: FDA / EU labeling standards (General guidelines)
    final numberMatch = RegExp(r'^([\d\.]+)').firstMatch(val);
    if (numberMatch == null) return 0.7; // Default cosmetic progress

    final number = double.tryParse(numberMatch.group(1) ?? '');
    if (number == null) return 0.7;

    double max = 0;
    final l = label.toLowerCase();

    if (l.contains('energy') || l.contains('calor'))
      max = 2000; // kcal
    else if (l.contains('fat'))
      max = 78; // g
    else if (l.contains('saturat'))
      max = 20; // g
    else if (l.contains('carb'))
      max = 275; // g
    else if (l.contains('sugar'))
      max = 50; // g
    else if (l.contains('fiber') || l.contains('fibre'))
      max = 28; // g
    else if (l.contains('protein'))
      max = 50; // g
    else if (l.contains('salt'))
      max = 6; // g (approx)
    else if (l.contains('sodium')) max = 2300; // mg

    if (max == 0) return 0.7; // Default if unknown nutrient

    return (number / max).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    // Extract number and unit if possible
    String number = value;
    String unit = '';

    // Simple regex to separate number and unit (e.g., "87 kcal")
    final match = RegExp(r'^([\d\.]+)\s*(.*)$').firstMatch(value);
    if (match != null) {
      number = match.group(1) ?? value;
      unit = match.group(2) ?? '';
    }

    final double progress = _calculateProgress(value, label);

    return Column(
      children: [
        SizedBox(
          width: 70.w,
          height: 70.w,
          child: Stack(
            children: [
              // Background Circle (Track)
              Center(
                child: SizedBox(
                  width: 70.w,
                  height: 70.w,
                  child: CircularProgressIndicator(
                    value: 1.0,
                    strokeWidth: 5.w,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isDark
                          ? Colors.grey.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.1),
                    ),
                  ),
                ),
              ),
              // Foreground Circle (Progress)
              Center(
                child: SizedBox(
                  width: 70.w,
                  height: 70.w,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 5.w,
                    strokeCap: StrokeCap.round,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      // Vibrant standard orange as requested
                      Colors.orange,
                    ),
                    backgroundColor: Colors.transparent,
                  ),
                ),
              ),
              // Text Content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      number,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : Colors.black87,
                        height: 1.0,
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Text(
                        unit,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: isDark ? Colors.white70 : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
