import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/components/ecommerce/loading_wrapper_widget.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_page_controller.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/views/eCommerce/categories/components/category_section.dart';

/// Main category page layout displaying all categories with their variants
class CategoryPageLayout extends ConsumerStatefulWidget {
  const CategoryPageLayout({super.key});

  @override
  ConsumerState<CategoryPageLayout> createState() => _CategoryPageLayoutState();
}

class _CategoryPageLayoutState extends ConsumerState<CategoryPageLayout> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool _hasLoadedVariants = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _refreshData() async {
    _hasLoadedVariants = false;

    // Refresh categories first
    ref.invalidate(categoryControllerProvider);

    // Wait a bit for categories to load
    await Future.delayed(const Duration(milliseconds: 100));

    // Then refresh category variants
    final categoriesAsyncValue = ref.read(categoryControllerProvider);
    categoriesAsyncValue.whenData((categories) {
      if (categories.isNotEmpty) {
        _hasLoadedVariants = true;
        ref.read(categoryPageControllerProvider.notifier).refresh(categories);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    bool isDark = isDarkMode();
    final categoriesAsyncValue = ref.watch(categoryControllerProvider);
    final categoryPageState = ref.watch(categoryPageControllerProvider);

    // Fetch variants if categories are loaded but variants haven't been fetched yet
    if (!_hasLoadedVariants) {
      categoriesAsyncValue.whenData((categories) {
        if (categories.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_hasLoadedVariants) {
              setState(() {
                _hasLoadedVariants = true;
              });
              ref
                  .read(categoryPageControllerProvider.notifier)
                  .fetchAllCategoryVariants(categories);
            }
          });
        }
      });
    }

    return LoadingWrapperWidget(
      isLoading: ref.watch(subCategoryControllerProvider),
      child: Scaffold(
        appBar: mainAppbar(
          context,
          title: 'Categories',
          showLeading: false, // No back button - accessed via bottom nav
          showCart: false, // Cart icon removed - using cart bubble instead
        ),
        backgroundColor: isDark ? Colors.black : EcommerceAppColor.offWhite,
        body: Stack(
          children: [
            categoriesAsyncValue.when(
              data: (categories) {
                if (categories.isEmpty) {
                  return _buildEmptyState(isDark);
                }

                return RefreshIndicator(
                  onRefresh: _refreshData,
                  child: ListView.builder(
                    padding: EdgeInsets.only(
                        top: 16.h, bottom: 60.h), // Reduced bottom padding
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return CategorySection(
                        category: categories[index],
                      );
                    },
                  ),
                );
              },
              error: (error, stackTrace) {
                return _buildErrorState(isDark, error.toString());
              },
              loading: () {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              },
            ),

            // Cart Bubble Widget
            const CartBubbleWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(
      List categories, int? selectedCategoryId, bool isDark) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
          width: 1,
        ),
      ),
      child: DropdownButton<int?>(
        isExpanded: true,
        value: selectedCategoryId,
        underline: SizedBox(),
        icon: Icon(
          Icons.arrow_drop_down,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
        hint: Text(
          'All Categories',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : Colors.black87,
        ),
        dropdownColor: isDark ? Colors.grey[850] : Colors.white,
        items: [
          DropdownMenuItem<int?>(
            value: null,
            child: Row(
              children: [
                Icon(
                  Icons.grid_view,
                  size: 20.sp,
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
                SizedBox(width: 12.w),
                Text('All Categories'),
              ],
            ),
          ),
          ...categories.map<DropdownMenuItem<int?>>((category) {
            return DropdownMenuItem<int?>(
              value: category.id,
              child: Row(
                children: [
                  // Category thumbnail
                  Container(
                    width: 24.w,
                    height: 24.h,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[800] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: category.thumbnail.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(4.r),
                            child: Image.network(
                              category.thumbnail,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.category,
                                  size: 14.sp,
                                  color: Colors.grey[400],
                                );
                              },
                            ),
                          )
                        : Icon(
                            Icons.category,
                            size: 14.sp,
                            color: Colors.grey[400],
                          ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      category.name,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
        onChanged: (value) {
          ref
              .read(categoryPageControllerProvider.notifier)
              .selectCategory(value);
          // Fetch variants for selected category if not already loaded
          if (value != null) {
            final controller =
                ref.read(categoryPageControllerProvider.notifier);
            if (controller.getCategoryVariants(value) == null) {
              controller.fetchCategoryVariants(value);
            }
          }
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 64.sp,
            color: isDark ? Colors.white38 : Colors.grey[400],
          ),
          SizedBox(height: 16.h),
          Text(
            'No categories available',
            style: TextStyle(
              fontSize: 18.sp,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(bool isDark, String error) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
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
              'Failed to load categories',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _refreshData,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
