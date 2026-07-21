import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/app_bar.dart';
import 'package:fishmongers/components/ecommerce/cart_bubble_widget.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
import 'package:fishmongers/controllers/eCommerce/recipe/recipe_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:fishmongers/views/eCommerce/recipes/components/recipe_card_item.dart';

class RecipesPageLayout extends ConsumerStatefulWidget {
  const RecipesPageLayout({super.key});

  @override
  ConsumerState<RecipesPageLayout> createState() => _RecipesPageLayoutState();
}

class _RecipesPageLayoutState extends ConsumerState<RecipesPageLayout> {
  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final state = ref.watch(recipePageControllerProvider);

    return Scaffold(
      appBar: mainAppbar(
        context,
        title: 'Recipes',
        showLeading: true,
        showCart: false,
      ),
      backgroundColor: isDark ? Colors.black : EcommerceAppColor.offWhite,
      body: Stack(
        children: [
          state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: EdgeInsets.only(top: 16.h, bottom: 80.h),
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    return RecipeCategorySection(category: category);
                  },
                ),
          const CartBubbleWidget(),
        ],
      ),
    );
  }
}

class RecipeCategorySection extends ConsumerStatefulWidget {
  final Category category;

  const RecipeCategorySection({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<RecipeCategorySection> createState() =>
      _RecipeCategorySectionState();
}

class _RecipeCategorySectionState extends ConsumerState<RecipeCategorySection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    bool isDark = isDarkMode();
    final controller = ref.read(recipePageControllerProvider.notifier);
    final state = ref.watch(recipePageControllerProvider);

    final recipes = state.categoryRecipes[widget.category.id];
    final isLoading = state.loadingCategories[widget.category.id] == true;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h, left: 16.w, right: 16.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
              if (_isExpanded && recipes == null) {
                controller.fetchRecipesForCategory(widget.category.id);
              }
            },
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: CachedNetworkImage(
                      imageUrl: widget.category.thumbnail,
                      width: 40.w,
                      height: 40.h,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[200]),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.category),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      widget.category.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            const Divider(height: 1),
            if (isLoading)
              Padding(
                padding: EdgeInsets.all(20.w),
                child: const Center(child: CircularProgressIndicator()),
              )
            else if (recipes == null || recipes.isEmpty)
              Padding(
                padding: EdgeInsets.all(20.w),
                child: const Text('No recipes found for this category'),
              )
            else
              Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  children: [
                    ...recipes.map((recipe) {
                      return RecipeCardItem(
                        recipe: recipe,
                        isDark: isDark,
                      );
                    }).toList(),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
