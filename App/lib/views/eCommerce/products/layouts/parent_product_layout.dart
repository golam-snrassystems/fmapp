import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/product/parent_product_controller.dart';
import 'package:fishmongers/models/eCommerce/product/recipe.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';

import 'package:fishmongers/generated/l10n.dart';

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

    String title = '';
    if (asyncValue.hasValue && asyncValue.value != null) {
      title = asyncValue.value!.product.name;
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      extendBodyBehindAppBar: true,
      extendBody: true,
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
            data: (parentProductResponse) {
              final product = parentProductResponse.product;
              final variants = parentProductResponse.variants;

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
                                itemCount: allImages.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentImageIndex = index;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  return Container(
                                    width: double.infinity,
                                    color: isDark
                                        ? Colors.grey[900]
                                        : Colors.grey[100],
                                    child: CachedNetworkImage(
                                      imageUrl: allImages[index],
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
                    ),

                    SizedBox(height: 24.h),

                    // Preference Category Sections (replaces similar products)
                    if (parentProductResponse.preferenceCategoryGroups.isNotEmpty)
                      ...parentProductResponse.preferenceCategoryGroups.expand((group) {
                        return group.categories.map((categoryData) {
                          if (categoryData.products.isEmpty) {
                            return SizedBox.shrink();
                          }
                          
                          return Container(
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
                                    categoryData.categoryName,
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
                                    itemCount: categoryData.products.length,
                                    itemBuilder: (context, index) {
                                      final variant = categoryData.products[index];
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
                          );
                        });
                      }).toList(),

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

  const _TabSection({
    required this.variants,
    required this.recipes,
    required this.productId,
    required this.isDark,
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
    _tabController = TabController(length: 2, vsync: this);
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
      return (widget.variants.length * 160.h) + 50.h;
    } else {
      // Recipes Tab Height
      if (widget.recipes.isEmpty) {
        return 100.h; // Default height for "No recipes" message
      }
      return (widget.recipes.length * 196.h) + 50.h;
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
              tabs: const [
                Tab(text: 'Available Variants'),
                Tab(text: 'Recipes'),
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
              widget.recipes.isEmpty
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.w),
                        child: Text(
                          'No recipes available yet',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color:
                                widget.isDark ? Colors.white70 : Colors.black54,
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
                            return _RecipeCard(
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

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final bool isDark;

  const _RecipeCard({
    required this.recipe,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _showRecipeDetailModal(context, recipe, isDark);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            children: [
              // Full-width Recipe Thumbnail
              CachedNetworkImage(
                imageUrl: recipe.thumbnail,
                width: double.infinity,
                height: 180.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: isDark ? Colors.grey[800] : Colors.grey[200],
                  child: Icon(
                    Icons.restaurant_menu,
                    size: 60.sp,
                    color: Colors.grey,
                  ),
                ),
              ),

              // Gradient overlay for better text visibility
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                      stops: [0.5, 1.0],
                    ),
                  ),
                ),
              ),

              // Recipe Info overlaid on bottom left
              Positioned(
                left: 16.w,
                right: 16.w,
                bottom: 16.h,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (recipe.ingredients.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        '${recipe.ingredients.length} ingredient${recipe.ingredients.length != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Text(
                          'View Recipe',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: EcommerceAppColor.orange,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(
                          Icons.arrow_forward,
                          size: 16.sp,
                          color: EcommerceAppColor.orange,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.5),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRecipeDetailModal(
      BuildContext context, Recipe recipe, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _RecipeDetailModal(
        recipe: recipe,
        isDark: isDark,
      ),
    );
  }
}

class _RecipeDetailModal extends StatelessWidget {
  final Recipe recipe;
  final bool isDark;

  const _RecipeDetailModal({
    required this.recipe,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[700] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Recipe Image
                      CachedNetworkImage(
                        imageUrl: recipe.thumbnail,
                        width: double.infinity,
                        height: 250.h,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: Icon(
                            Icons.restaurant_menu,
                            size: 80.sp,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.all(20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Recipe Title
                            Text(
                              recipe.title,
                              style: TextStyle(
                                fontSize: 24.sp,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),

                            SizedBox(height: 24.h),

                            // Instructions Section (moved above ingredients)
                            if (recipe.description != null &&
                                recipe.description!.isNotEmpty) ...[
                              Text(
                                'Instructions',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Html(
                                data: recipe.description!
                                    .replaceAll('\n', '<br>'),
                                style: {
                                  "body": Style(
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    fontSize: FontSize(15.sp),
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                    lineHeight: LineHeight(1.6),
                                  ),
                                  "p": Style(
                                    fontSize: FontSize(15.sp),
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.black87,
                                    lineHeight: LineHeight(1.6),
                                    margin: Margins.only(bottom: 12.h),
                                  ),
                                  "img": Style(
                                    width: Width.auto(),
                                    height: Height.auto(),
                                    margin: Margins.symmetric(vertical: 8.h),
                                  ),
                                  "div": Style(
                                    margin: Margins.only(bottom: 8.h),
                                  ),
                                },
                                extensions: [
                                  TagExtension(
                                    tagsToExtend: {"img"},
                                    builder: (extensionContext) {
                                      final src = extensionContext.attributes['src'];
                                      if (src == null || src.isEmpty) {
                                        return SizedBox.shrink();
                                      }
                                      
                                      // Parse style attribute for width and float
                                      final style = extensionContext.attributes['style'] ?? '';
                                      final classAttr = extensionContext.attributes['class'] ?? '';
                                      
                                      double? width;
                                      Alignment alignment = Alignment.centerLeft;
                                      CrossAxisAlignment crossAlignment = CrossAxisAlignment.start;
                                      
                                      // Check for float in style or class
                                      if (style.contains('float: right') || classAttr.contains('note-float-right')) {
                                        alignment = Alignment.centerRight;
                                        crossAlignment = CrossAxisAlignment.end;
                                      } else if (style.contains('float: left') || classAttr.contains('note-float-left')) {
                                        alignment = Alignment.centerLeft;
                                        crossAlignment = CrossAxisAlignment.start;
                                      } else if (style.contains('text-align: center') || classAttr.contains('note-align-center')) {
                                        alignment = Alignment.center;
                                        crossAlignment = CrossAxisAlignment.center;
                                      }
                                      
                                      // Parse width from style
                                      if (style.contains('width:')) {
                                        final widthMatch = RegExp(r'width:\s*(\d+)%').firstMatch(style);
                                        if (widthMatch != null) {
                                          final percentage = int.parse(widthMatch.group(1)!);
                                          width = MediaQuery.of(context).size.width * 0.9 * (percentage / 100);
                                        } else {
                                          // Try to parse pixel width
                                          final pxMatch = RegExp(r'width:\s*(\d+)px').firstMatch(style);
                                          if (pxMatch != null) {
                                            width = double.parse(pxMatch.group(1)!);
                                          }
                                        }
                                      }
                                      
                                      // Default width if not specified
                                      width ??= MediaQuery.of(context).size.width * 0.9;
                                      
                                      return Padding(
                                        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
                                        child: Align(
                                          alignment: alignment,
                                          child: CachedNetworkImage(
                                            imageUrl: src,
                                            width: width,
                                            fit: BoxFit.contain,
                                            placeholder: (context, url) => Container(
                                              width: width,
                                              height: 200.h,
                                              color: isDark ? Colors.grey[800] : Colors.grey[200],
                                              child: Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              width: width,
                                              height: 200.h,
                                              color: isDark ? Colors.grey[800] : Colors.grey[200],
                                              child: Icon(
                                                Icons.broken_image,
                                                size: 60.sp,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 24.h),
                            ],

                            // Ingredients Section (as product cards)
                            if (recipe.ingredients.isNotEmpty) ...[
                              Text(
                                'Ingredients',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              ...recipe.ingredients.map((ingredient) {
                                if (ingredient.variant == null) {
                                  return SizedBox.shrink();
                                }

                                return Container(
                                  margin: EdgeInsets.only(bottom: 12.h),
                                  child: _IngredientCard(
                                    variant: ingredient.variant!,
                                    quantity: ingredient.quantity,
                                    isDark: isDark,
                                  ),
                                );
                              }),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IngredientCard extends StatelessWidget {
  final ProductVariant variant;
  final String? quantity;
  final bool isDark;

  const _IngredientCard({
    required this.variant,
    this.quantity,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to parent product page
        context.nav.pushNamed(
          Routes.getParentProductViewRouteName(AppConstants.appServiceName),
          arguments: variant.productId,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[850] : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                bottomLeft: Radius.circular(12.r),
              ),
              child: CachedNetworkImage(
                imageUrl: variant.thumbnail,
                width: 80.w,
                height: 80.h,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                  child: Icon(Icons.image, color: Colors.grey, size: 30.sp),
                ),
              ),
            ),

            // Product Info
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quantity badge if available
                    if (quantity != null && quantity!.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color:
                              EcommerceAppColor.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          quantity!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: EcommerceAppColor.orange,
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                    ],

                    // Product Name
                    Text(
                      variant.displayName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 4.h),

                    // Price
                    Row(
                      children: [
                        if (variant.discountPrice > 0) ...[
                          Text(
                            '₹${variant.discountPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: EcommerceAppColor.orange,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '₹${variant.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ] else ...[
                          Text(
                            '₹${variant.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: EcommerceAppColor.orange,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Arrow icon
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 16.sp,
                color: isDark ? Colors.grey[600] : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
