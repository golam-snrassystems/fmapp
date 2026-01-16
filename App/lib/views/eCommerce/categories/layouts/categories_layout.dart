import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_products_controller.dart';

import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/categories/components/expandable_category_tile.dart';

class EcommerceCategoriesLayout extends ConsumerWidget {
  const EcommerceCategoriesLayout({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isDark = isDarkMode();
    return LoadingWrapperWidget(
      isLoading: ref.watch(subCategoryControllerProvider),
      child: Scaffold(
        appBar: mainAppbar(context, title: 'All Categories'),
        backgroundColor: isDark ? Colors.black : Colors.white,
        body: Consumer(
          builder: (context, ref, _) {
            final asyncValue = ref.watch(categoryControllerProvider);
            return asyncValue.when(
              data: (categoryList) => RefreshIndicator(
                onRefresh: () async {
                  // Clear category products cache on refresh
                  ref.read(categoryProductsControllerProvider.notifier).clearAll();
                  // Refresh categories
                  ref.refresh(categoryControllerProvider).value;
                },
                child: Container(
                  color: isDark ? Colors.black : EcommerceAppColor.offWhite,
                  child: AnimationLimiter(
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      itemCount: categoryList.length,
                      itemBuilder: (BuildContext context, int index) {
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 375),
                          child: SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: ExpandableCategoryTile(
                                category: categoryList[index],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              error: (error, stackTrace) => Center(
                child: Text(
                  error.toString(),
                ),
              ),
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
            );
          },
        ),
      ),
    );
  }
}
