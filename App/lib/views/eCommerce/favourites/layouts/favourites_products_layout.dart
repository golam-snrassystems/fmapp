import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';

import 'package:fishmongers/views/eCommerce/products/components/list_product_card.dart';

class FavouritesProductsLayout extends ConsumerStatefulWidget {
  const FavouritesProductsLayout({super.key});

  static late ScrollController scrollController;

  @override
  ConsumerState<FavouritesProductsLayout> createState() =>
      _FavouritesProductsLayoutState();
}

class _FavouritesProductsLayoutState
    extends ConsumerState<FavouritesProductsLayout> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      FavouritesProductsLayout.scrollController = ScrollController();
      ref.read(productVariantControllerProvider.notifier).getFavoriteVariants();
    });
    super.initState();
  }

  @override
  void dispose() {
    FavouritesProductsLayout.scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        title: Text(S.of(context).favorites),
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          _buildListProductsWidget(context: context),
          const CartBubbleWidget(),
        ],
      ),
    );
  }

  Widget _buildListProductsWidget({required BuildContext context}) {
    return AnimationLimiter(
      child: ref.watch(productVariantControllerProvider)
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ref
                  .watch(productVariantControllerProvider.notifier)
                  .favoriteVariants
                  .isEmpty
              ? Center(
                  child: Text(
                    'Favorite products not found!',
                    style: AppTextStyle(context).subTitle,
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.only(top: 10.h, bottom: 120.h),
                  controller: FavouritesProductsLayout.scrollController,
                  itemCount: ref
                      .watch(productVariantControllerProvider.notifier)
                      .favoriteVariants
                      .length,
                  itemBuilder: (context, index) {
                    final variant = ref
                        .watch(productVariantControllerProvider.notifier)
                        .favoriteVariants[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 500),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: ListProductCard(
                            variant: variant,
                            onTap: () {
                              print("tap");
                              context.nav.pushNamed(
                                  Routes.getProductDetailsRouteName(
                                    AppConstants.appServiceName,
                                  ),
                                  arguments: variant.id);
                            },
                            onTapRemove: () {
                              debugPrint(variant.id.toString());
                              ref
                                  .read(
                                      productVariantControllerProvider.notifier)
                                  .toggleFavorite(variantId: variant.id)
                                  .then((_) {
                                setState(() {});
                              });
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
