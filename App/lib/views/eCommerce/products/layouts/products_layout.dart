import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/active_orders_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/product_not_found.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/config/theme.dart';


import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/products/components/product_loader.dart';

import '../../../../controllers/eCommerce/dashboard/dashboard_controller.dart';
import '../../../../controllers/misc/misc_controller.dart';

class EcommerceProductsLayout extends ConsumerStatefulWidget {
  final int? categoryId;
  final String? sortType;
  final String categoryName;
  final int? subCategoryId;
  final String? shopName;
  final List<SubCategory>? subCategories;
  final List<int>? variantIds;
  final List<int>? productIds;

  const EcommerceProductsLayout({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.sortType,
    this.subCategoryId,
    this.shopName,
    this.subCategories,
    this.variantIds,
    this.productIds,
  });

  @override
  ConsumerState<EcommerceProductsLayout> createState() =>
      _EcommerceProductsLayoutState();
}

class _EcommerceProductsLayoutState
    extends ConsumerState<EcommerceProductsLayout> {
  final ScrollController scrollController = ScrollController();
  ScrollController? categoryScrollController;
  Timer? _autoScrollTimer;
  bool _isAutoScrolling = true;

  bool isHeaderVisible = true;

  int page = 1;
  int perPage = 20;
  double scrollPosition = 0.0;
  bool isLastPosition = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedCategoryByIndex.notifier).state = null;
      ref.watch(productVariantControllerProvider.notifier).clearVariants();
      _fetchProducts(isPagination: false);
    });

    scrollController.addListener(_scrollListener);
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer =
        Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (_isAutoScrolling &&
          categoryScrollController != null &&
          categoryScrollController!.hasClients) {
        double currentScroll = categoryScrollController!.position.pixels;
        double maxScroll = categoryScrollController!.position.maxScrollExtent;

        if (currentScroll >= maxScroll) {
          timer.cancel();
          _isAutoScrolling = false;
        } else {
          categoryScrollController!.jumpTo(currentScroll + 0.5);
        }
      }
    });
  }

  void _scrollListener() {
    debugPrint("listener");
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      setState(() {
        isLastPosition = true;
        scrollPosition = scrollController.position.pixels;
      });
      debugPrint('Call fetch more products');
      _fetchMoreProducts();
    }
  }

  void _fetchProducts({required bool isPagination}) {
    // Check if we are showing ad products (filtering by IDs)
    if ((widget.variantIds != null && widget.variantIds!.isNotEmpty) ||
        (widget.productIds != null && widget.productIds!.isNotEmpty)) {
      ref.read(productVariantControllerProvider.notifier).getAdProducts(
            variantIds: widget.variantIds,
            productIds: widget.productIds,
            page: page,
            perPage: perPage,
            isPagination: isPagination,
          );
    } else {
      // Use the existing ProductVariant index endpoint with category_id and search params
      ref
          .read(productVariantControllerProvider.notifier)
          .getCategoryWiseProductVariants(
            categoryId: widget.categoryId!,
            page: page,
            perPage: perPage,
             isPagination: isPagination,
             sortBy: widget.sortType,
             search: null,
           );

    }
  }

  void _fetchMoreProducts() {
    final variantNotifier = ref.read(productVariantControllerProvider.notifier);
    if (variantNotifier.variants.length < variantNotifier.total! &&
        !ref.watch(productVariantControllerProvider)) {
      page++;
      _fetchProducts(isPagination: true);
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    scrollController.dispose();
    categoryScrollController?.dispose();
    super.dispose();
  }


  void scrollAndJump() {
    if (isLastPosition && scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scrollController.jumpTo(scrollPosition);
        setState(() {
          isLastPosition = false;
        });
      });
    }
  }

  String? getSelectedCategoryTitle() {
    int? index = ref.watch(selectedCategoryByIndex);
    List<Category> categoryList =
        ref.watch(dashboardControllerProvider).value?.categories ?? [];
    if (index != null && categoryList.isNotEmpty) {
      return categoryList[index].name;
    } else {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: isDark ? Theme.of(context).primaryColor : Colors.white,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    ));
    return Scaffold(
        backgroundColor: isDark ? Colors.black : Colors.white,
        extendBodyBehindAppBar: false,
        body: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CustomScrollView(
              controller: scrollController,
              // cacheExtent: 150.h,
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  floating: true,
                  primary: true,
                  elevation: 0,
                  automaticallyImplyLeading: false,
                  backgroundColor: isDark ? Theme.of(context).primaryColor : Colors.white,
                  expandedHeight: 115.h,
                  collapsedHeight: 115.h,

                  toolbarHeight: 0,
                  titleSpacing: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        color: isDark ? Theme.of(context).primaryColor : Colors.white,
                        border: isDark
                            ? null
                            : Border(
                                bottom: BorderSide(
                                  color: Colors.grey.withValues(alpha: 0.2),
                                  width: 1.h,
                                ),
                              ),
                      ),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Gap(2.h),
                          _buildCategoryListSegment(),
                          Gap(5.h),
                        ],
                      ),
                    ),
                  ),
                ),

                SliverPadding(
                    padding: EdgeInsets.only(
                        left: 16.w, right: 16.w, top: 8.h, bottom: 80.h),
                    sliver: _buildProductsWidget(context))
              ],
            ),
            const CartBubbleWidget(),
          ],
        ));
  }

  Widget _buildCategoryListSegment() {
    bool isDark = isDarkMode();
    final dashboardData = ref.watch(dashboardControllerProvider);
    return dashboardData.when(
      data: (dashboard) {
        final categories = dashboard.categories ?? [];
        if (categories.isEmpty) return const SizedBox.shrink();

        // Autoscroll to selected category and handle infinite scroll
        final selectedIndex =
            categories.indexWhere((c) => c.id == widget.categoryId);

        if (categoryScrollController == null) {
          final itemWidth =
              100.w; // Increased from 82.w (88.w width + 12.w margin)
          final screenWidth = MediaQuery.of(context).size.width;

          final int startIndex = selectedIndex != -1 ? selectedIndex : 0;

          final targetOffset =
              (startIndex * itemWidth) - (screenWidth / 2) + (itemWidth / 2);

          // Get max scroll extent approximation to avoid over-scrolling
          final maxOffset = (categories.length * itemWidth) - screenWidth;
          double initialOffset = targetOffset;
          if (initialOffset < 0) initialOffset = 0;
          if (maxOffset > 0 && initialOffset > maxOffset)
            initialOffset = maxOffset;

          categoryScrollController = ScrollController(
            initialScrollOffset: initialOffset,
          );

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _startAutoScroll();
            }
          });
        }

        return SizedBox(
          height: 95.h,
          child: Listener(
            onPointerDown: (_) {
              _isAutoScrolling = false;
              _autoScrollTimer?.cancel();
            },
            child: ListView.builder(
              controller: categoryScrollController!,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: categories.length,
              itemExtent: 100.w,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = category.id == widget.categoryId;
                return GestureDetector(
                  onTap: () {
                    if (isSelected) return;
                    context.nav.pushReplacementNamed(
                      Routes.getProductsViewRouteName(
                          AppConstants.appServiceName),
                      arguments: [
                        category.id,
                        category.name,
                        null,
                        null,
                        null,
                        category.subCategories,
                      ],
                    );
                  },
                  child: Container(
                    width: 88.w,
                    margin: EdgeInsets.only(right: 12.w),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(2.r),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? (isDark ? Colors.white : Theme.of(context).primaryColor)
                                  : Colors.transparent,
                              width: 2.r,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 34.r,
                            backgroundColor: Colors.transparent,
                            backgroundImage:
                                CachedNetworkImageProvider(category.thumbnail),
                          ),
                        ),
                        Gap(4.h),
                        Text(
                          category.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                            fontSize: 13.sp,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }



  Widget _buildProductsWidget(BuildContext context) {
    final variantController =
        ref.watch(productVariantControllerProvider.notifier);
    final isLoading = ref.watch(productVariantControllerProvider);
    final variants = variantController.variants;

    if (isLoading && variants.isEmpty) {
      return SliverToBoxAdapter(
        child: productLoader(context, isGrid: false),
      );
    }

    if (variants.isEmpty) {
      return const SliverToBoxAdapter(
        child: ProductNotFoundWidget(),
      );
    }

    Duration animationDuration = const Duration(milliseconds: 75);

    // ✅ Always use List layout
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final variant = variants[index];
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: animationDuration,
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: ListProductCard(
                  margin: EdgeInsets.only(bottom: 16.h),
                  variant: variant,
                  onTap: () => context.nav.pushNamed(
                    Routes.getParentProductViewRouteName(
                        AppConstants.appServiceName),
                    arguments: variant.productId,
                  ),
                ),
              ),
            ),
          );
        },
        childCount: variants.length,
      ),
    );
  }

  final selectedSubCategory = StateProvider<int>((value) => 0);
}

class FilterCategory {
  final int? id;
  final String name;

  FilterCategory({this.id, required this.name});
}

// Widget _buildProductsWidget(BuildContext context) {
//   final productController = ref.watch(productControllerProvider.notifier);
//   final products = productController.products;
//
//   if (ref.watch(productControllerProvider)) {
//     return productLoader(context, isGrid: !isList);
//   }
//
//   if (products.isEmpty) {
//     return const ProductNotFoundWidget();
//   }
//
//   return isList
//       ? _buildListProductsWidget(context)
//       : _buildGridProductsWidget(context);
// }
//
// Widget _buildListProductsWidget(BuildContext context) {
//   final products = ref.watch(productControllerProvider.notifier).products;
//
//   return AnimatedContainer(
//     duration: const Duration(milliseconds: 500),
//     child: AnimationLimiter(
//       child: ListView.builder(
//         // controller: scrollController,
//         physics: NeverScrollableScrollPhysics(),
//         shrinkWrap: true,
//         padding: EdgeInsets.symmetric(vertical: 10.h),
//         itemCount: products.length,
//         itemBuilder: (context, index) {
//           // if (isLastPosition && scrollController.hasClients) {
//           //   WidgetsBinding.instance.addPostFrameCallback((_) {
//           //     scrollController.jumpTo(scrollPosition);
//           //     setState(() {
//           //       isLastPosition = false;
//           //     });
//           //   });
//           // }
//           final product = products[index];
//           return AnimationConfiguration.staggeredList(
//             position: index,
//             duration: const Duration(milliseconds: 500),
//             child: SlideAnimation(
//               verticalOffset: 50.0,
//               child: FadeInAnimation(
//                 child: ListProductCard(
//                   product: product,
//                   onTap: () => context.nav.pushNamed(
//                     Routes.getProductDetailsRouteName(
//                         AppConstants.appServiceName),
//                     arguments: product.id,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     ),
//   );
// }
//
// Widget _buildGridProductsWidget(BuildContext context) {
//   final products = ref.watch(productControllerProvider.notifier).products;
//
//   return AnimationLimiter(
//     child: GridView.builder(
//       // controller: scrollController,
//       physics: NeverScrollableScrollPhysics(),
//       padding:
//           EdgeInsets.only(left: 16.w, right: 16.w, top: 20.h, bottom: 90.h),
//       shrinkWrap: true,
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16.w,
//         mainAxisSpacing: 16.w,
//         mainAxisExtent: 264.h,
//       ),
//       itemCount: products.length,
//       itemBuilder: (context, index) {
//         // if (isLastPosition && scrollController.hasClients) {
//         //   WidgetsBinding.instance.addPostFrameCallback((_) {
//         //     scrollController.jumpTo(scrollPosition);
//         //     setState(() {
//         //       isLastPosition = false;
//         //     });
//         //   });
//         // }
//         final product = products[index];
//         return AnimationConfiguration.staggeredGrid(
//           duration: const Duration(milliseconds: 375),
//           position: index,
//           columnCount: 2,
//           child: ScaleAnimation(
//             child: PopularProductCard(
//               paddingRight: 0,
//               product: product,
//               onTap: () => context.nav.pushNamed(
//                 Routes.getProductDetailsRouteName(
//                     AppConstants.appServiceName),
//                 arguments: product.id,
//               ),
//             ),
//           ),
//         );
//       },
//     ),
//   );
// }
