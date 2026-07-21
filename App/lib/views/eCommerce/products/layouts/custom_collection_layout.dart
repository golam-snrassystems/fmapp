import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/product_not_found.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';
import 'package:fishmongers/views/eCommerce/products/components/product_loader.dart';
import 'package:fishmongers/config/theme.dart';

class CustomCollectionLayout extends ConsumerStatefulWidget {
  final String title;
  final List<int>? variantIds;
  final List<int>? productIds;

  const CustomCollectionLayout({
    super.key,
    required this.title,
    this.variantIds,
    this.productIds,
  });

  @override
  ConsumerState<CustomCollectionLayout> createState() => _CustomCollectionLayoutState();
}

class _CustomCollectionLayoutState extends ConsumerState<CustomCollectionLayout> {
  final ScrollController scrollController = ScrollController();
  int page = 1;
  int perPage = 20;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productVariantControllerProvider.notifier).clearVariants();
      _fetchProducts(isPagination: false);
    });
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      _fetchMoreProducts();
    }
  }

  void _fetchProducts({required bool isPagination}) {
    ref.read(productVariantControllerProvider.notifier).getAdProducts(
          variantIds: widget.variantIds,
          productIds: widget.productIds,
          page: page,
          perPage: perPage,
          isPagination: isPagination,
        );
  }

  void _fetchMoreProducts() {
    final variantNotifier = ref.read(productVariantControllerProvider.notifier);
    if (variantNotifier.variants.length < (variantNotifier.total ?? 0) &&
        !ref.watch(productVariantControllerProvider)) {
      page++;
      _fetchProducts(isPagination: true);
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(productVariantControllerProvider);
    final variants = ref.watch(productVariantControllerProvider.notifier).variants;
    final total = ref.watch(productVariantControllerProvider.notifier).total;
    final isDark = isDarkMode();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(
            color: colors(context).headingColor,
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: colors(context).headingColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          variants.isEmpty && isLoading
              ? productLoader(context)
              : variants.isEmpty && !isLoading
                  ? const ProductNotFoundWidget()
                  : RefreshIndicator(
                      onRefresh: () async {
                        page = 1;
                        _fetchProducts(isPagination: false);
                      },
                      child: AnimationLimiter(
                        child: ListView.separated(
                          controller: scrollController,
                          padding: EdgeInsets.all(16.w),
                          itemCount: variants.length + (isLoading ? 1 : 0),
                          separatorBuilder: (context, index) => Gap(12.h),
                          itemBuilder: (context, index) {
                            if (index == variants.length) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: ListProductCard(
                                    variant: variants[index],
                                    onTap: () {
                                      context.nav.pushNamed(
                                        Routes.getParentProductViewRouteName(
                                            AppConstants.appServiceName),
                                        arguments: variants[index].productId,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
          const CartBubbleWidget(),
        ],
      ),
    );
  }
}
