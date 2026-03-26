import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/back_button.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/custom_search_field.dart';
import 'package:fishmongers/components/ecommerce/product_not_found.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/products/components/product_loader.dart';

import '../../../../controllers/eCommerce/dashboard/dashboard_controller.dart';
import '../../../../controllers/misc/misc_controller.dart';
import '../../../../utils/opacity_primary_color.dart';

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
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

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
            search:
                searchController.text.isNotEmpty ? searchController.text : null,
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
    _debounce?.cancel();
    searchController.dispose();
    scrollController.dispose();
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
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: GlobalFunction.getContainerColor()));
    bool isDark = isDarkMode();
    return Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(0),
          child: AppBar(
            elevation: 0,
            automaticallyImplyLeading: false,
            backgroundColor: isDark ? Colors.black : Colors.white,
          ),
        ),
        // resizeToAvoidBottomInset: false,
        backgroundColor: isDark ? Colors.black : Colors.white,
        body: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CustomScrollView(
              controller: scrollController,
              // cacheExtent: 150.h,
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  floating: true,
                  centerTitle: false,
                  titleSpacing: 0,
                  automaticallyImplyLeading: false,
                  backgroundColor: GlobalFunction.getContainerColor(),
                  title: _customHeaderAppBarWidget(),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    maxExtentS: 62.h,
                    child: _buildFilterRow(context),
                  ),
                ),
                SliverPadding(
                    padding: EdgeInsets.all(16.r),
                    sliver: _buildProductsWidget(context))
              ],
            ),
            const CartBubbleWidget(),
          ],
        ));
  }

  Widget _customHeaderAppBarWidget() {
    return _buildHeaderRow(context);
  }

  Widget _buildHeaderRow(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      color: GlobalFunction.getContainerColor(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLeftRow(context),
          _buildRightRow(context),
        ],
      ),
    );
  }

  Widget _buildLeftRow(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          backButton(context),
          // IconButton(
          //   visualDensity: VisualDensity.compact,
          //   onPressed: () => context.nav.pop(context),
          //   icon: Icon(Icons.arrow_back, size: 24.h),
          // ),
          Gap(16.w),
          Expanded(
            child: Text(
              widget.shopName ??
                  getSelectedCategoryTitle() ??
                  widget.categoryName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle(context)
                  .subTitle
                  .copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ),
          Gap(4.w),
        ],
      ),
    );
  }

  Widget _buildRightRow(BuildContext context) {
    bool isDark = isDarkMode();
    return const SizedBox.shrink();
  }

  Widget _buildFilterRow(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w)
          .copyWith(top: 8.h, bottom: 8.h),
      color: GlobalFunction.getContainerColor(),
      child: SizedBox(
        height: 45.h,
        child: CustomSearchField(
          name: 'searchProduct',
          fillColor: getOpacityPrimaryColor(context),
          contentPaddingVertical: 0,
          hintText: S.of(context).searchProduct,
          textInputType: TextInputType.text,
          controller: searchController,
          onChanged: (value) {
            // Cancel previous timer if it exists
            if (_debounce?.isActive ?? false) _debounce!.cancel();

            // Start new timer - search after 500ms of no typing
            _debounce = Timer(const Duration(milliseconds: 500), () {
              page = 1;
              _fetchProducts(isPagination: false);
            });
          },
          widget: Padding(
            padding: EdgeInsets.only(left: 16.w, right: 5.w),
            child: SvgPicture.asset(
              Assets.svg.searchHome,
              colorFilter: ColorFilter.mode(
                Color(0xFF687387),
                BlendMode.srcIn,
              ),
              height: 24.h,
              width: 24.w,
            ),
          ),
        ),
      ),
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.child,
    this.maxExtentS = 80.0,
  });

  final Widget child;
  final double maxExtentS;
  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get maxExtent => maxExtentS;

  @override
  double get minExtent => maxExtentS;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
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
