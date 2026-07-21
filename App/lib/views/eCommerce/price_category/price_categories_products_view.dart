import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/product_not_found.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/models/eCommerce/category/price_category.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/views/eCommerce/home/components/price_category_card.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/products/components/product_loader.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';

class PriceCategoriesProductsView extends ConsumerStatefulWidget {
  final PriceCategory initialCategory;

  const PriceCategoriesProductsView({
    super.key,
    required this.initialCategory,
  });

  @override
  ConsumerState<PriceCategoriesProductsView> createState() =>
      _PriceCategoriesProductsViewState();
}

class _PriceCategoriesProductsViewState
    extends ConsumerState<PriceCategoriesProductsView> {
  late PriceCategory _selectedCategory;
  int _page = 1;
  final int _perPage = 20;
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();
  int _currentCategoryIndex = 0;
  double _pullDistance = 0.0;
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dashboard = ref.read(dashboardControllerProvider).value;
      if (dashboard != null) {
        final categories = dashboard.priceCategories ?? [];
        _currentCategoryIndex =
            categories.indexWhere((c) => c.id == _selectedCategory.id);
        if (_currentCategoryIndex != -1) {
          _scrollToSelectedCategory(immediate: true);
        }
      }
      _fetchProducts();
    });
  }

  void _scrollToSelectedCategory({bool immediate = false}) {
    if (!_horizontalScrollController.hasClients) return;

    final offset = _currentCategoryIndex * 158.w;
    if (immediate) {
      _horizontalScrollController.jumpTo(offset);
    } else {
      _horizontalScrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _fetchProducts({bool isPagination = false}) {
    if (!isPagination) {
      _page = 1;
      ref.read(productVariantControllerProvider.notifier).clearVariants();
      if (_verticalScrollController.hasClients) {
        _verticalScrollController.jumpTo(0);
      }
    }

    final filterModel = ProductFilterModel(
      priceCategoryId: _selectedCategory.id,
    );

    ref.read(productVariantControllerProvider.notifier).getProductVariants(
          filterModel: filterModel,
          page: _page,
          perPage: _perPage,
          isPagination: isPagination,
        );
  }

  void _loadNextCategory() {
    if (_isTransitioning) return;

    final dashboard = ref.read(dashboardControllerProvider).value;
    if (dashboard == null) return;

    final categories = dashboard.priceCategories ?? [];
    if (_currentCategoryIndex < categories.length - 1) {
      _isTransitioning = true;
      setState(() {
        _currentCategoryIndex++;
        _selectedCategory = categories[_currentCategoryIndex];
        _page = 1;
        _pullDistance = 0.0;
      });
      _scrollToSelectedCategory();
      _fetchProducts(isPagination: false);

      Future.delayed(const Duration(milliseconds: 500), () {
        _isTransitioning = false;
      });
      debugPrint('➡️ Switching to next category: ${_selectedCategory.name}');
    }
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardData = ref.watch(dashboardControllerProvider);
    final variantState = ref.watch(productVariantControllerProvider);
    final variantController =
        ref.watch(productVariantControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Shop by Price',
          style: AppTextStyle(context).title.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Column(
            children: [
              // Horizontal Category List
              dashboardData.when(
                data: (dashboard) {
                  final categories = dashboard.priceCategories ?? [];
                  if (categories.isEmpty) return const SizedBox.shrink();

                  return Container(
                    height: 210.h,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ListView.builder(
                      controller: _horizontalScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final isSelected = category.id == _selectedCategory.id;

                        return Opacity(
                          opacity: isSelected ? 1.0 : 0.6,
                          child: PriceCategoryCard(
                            category: category,
                            showTitle: true,
                            onTap: () {
                              if (isSelected) return;
                              setState(() {
                                _selectedCategory = category;
                                _currentCategoryIndex = index;
                              });
                              _scrollToSelectedCategory();
                              _fetchProducts();
                            },
                          ),
                        );
                      },
                    ),
                  );
                },
                loading: () => SizedBox(height: 210.h),
                error: (_, __) => const SizedBox.shrink(),
              ),

              // Product List
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (variantState) return true;

                    // Handle pull-to-next logic
                    final bool isAtBottom = scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 10; // small buffer
                    
                    if (scrollInfo is ScrollUpdateNotification || scrollInfo is OverscrollNotification) {
                      if (isAtBottom && _page >= (variantController.lastPage ?? 1)) {
                        final overscroll = scrollInfo.metrics.pixels - scrollInfo.metrics.maxScrollExtent;
                        if (overscroll > 0) {
                          setState(() {
                            _pullDistance = overscroll;
                          });

                          if (_pullDistance > 100.h) {
                            _loadNextCategory();
                          }
                        }
                      } else if (_pullDistance > 0 && !isAtBottom) {
                        setState(() {
                          _pullDistance = 0.0;
                        });
                      }
                    }

                    // Handle normal pagination
                    if (!variantState &&
                        scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 200.h) {
                      if (_page < (variantController.lastPage ?? 1)) {
                        _page++;
                        _fetchProducts(isPagination: true);
                      }
                    }
                    return true;
                  },
                  child: _buildProductList(variantState, variantController),
                ),
              ),
            ],
          ),
          const CartBubbleWidget(),
        ],
      ),
    );
  }

  Widget _buildProductList(
      bool isLoading, ProductVariantController controller) {
    final variants = controller.variants;
    final dashboard = ref.read(dashboardControllerProvider).value;
    final hasNextCategory = dashboard != null &&
        _currentCategoryIndex < (dashboard.priceCategories?.length ?? 0) - 1;

    if (isLoading && variants.isEmpty) {
      return productLoader(context, isGrid: false);
    }

    if (variants.isEmpty) {
      return const Center(child: ProductNotFoundWidget());
    }

    return ListView.builder(
      controller: _verticalScrollController,
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h, bottom: 80.h),
      itemCount: variants.length + (isLoading ? 1 : 0) + (hasNextCategory ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < variants.length) {
          final variant = variants[index];
          return ListProductCard(
            margin: EdgeInsets.only(bottom: 16.h),
            variant: variant,
            onTap: () => context.nav.pushNamed(
              Routes.getParentProductViewRouteName(AppConstants.appServiceName),
              arguments: variant.productId,
            ),
          );
        } else if (index == variants.length && isLoading) {
          return const Center(child: CircularProgressIndicator());
        } else {
          // Pull to next footer
          return _buildPullToNextFooter();
        }
      },
    );
  }

  Widget _buildPullToNextFooter() {
    final isTriggered = _pullDistance > 80.h;
    return Container(
      height: 100.h + _pullDistance,
      padding: EdgeInsets.only(bottom: 20.h),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isTriggered ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_double_arrow_up_rounded,
            color: Theme.of(context).primaryColor.withOpacity(0.5),
          ),
          Gap(8.h),
          Text(
            isTriggered ? 'Release to load next category' : 'Scroll to go next',
            style: AppTextStyle(context).bodyTextSmall.copyWith(
                  color: Theme.of(context).hintColor,
                  fontWeight: isTriggered ? FontWeight.bold : FontWeight.normal,
                ),
          ),
          if (_pullDistance > 10.h) ...[
            Gap(12.h),
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                value: (_pullDistance / 80.h).clamp(0.0, 1.0),
                strokeWidth: 2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
