import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/eCommerce/product/product_variant_controller.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart'
    hide Category;

/// Provider for category page controller
final categoryPageControllerProvider =
    StateNotifierProvider<CategoryPageController, CategoryPageState>((ref) {
  return CategoryPageController(ref);
});

/// State for category page
class CategoryPageState {
  final bool isLoading;
  final String? error;
  final Map<int, List<ProductVariant>> categoryVariants;
  final Map<int, bool> categoryLoadingStates;
  final Map<int, String?> categoryErrors;
  final int? selectedCategoryId; // null means "All Categories"

  CategoryPageState({
    this.isLoading = false,
    this.error,
    this.categoryVariants = const {},
    this.categoryLoadingStates = const {},
    this.categoryErrors = const {},
    this.selectedCategoryId,
  });

  CategoryPageState copyWith({
    bool? isLoading,
    String? error,
    Map<int, List<ProductVariant>>? categoryVariants,
    Map<int, bool>? categoryLoadingStates,
    Map<int, String?>? categoryErrors,
    int? selectedCategoryId,
    bool clearSelectedCategory = false,
  }) {
    return CategoryPageState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      categoryVariants: categoryVariants ?? this.categoryVariants,
      categoryLoadingStates:
          categoryLoadingStates ?? this.categoryLoadingStates,
      categoryErrors: categoryErrors ?? this.categoryErrors,
      selectedCategoryId: clearSelectedCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
    );
  }
}

/// Controller for category page
class CategoryPageController extends StateNotifier<CategoryPageState> {
  final Ref ref;

  CategoryPageController(this.ref) : super(CategoryPageState());

  /// Fetch variants for a specific category
  Future<void> fetchCategoryVariants(int categoryId) async {
    // Set loading state for this category
    state = state.copyWith(
      categoryLoadingStates: {
        ...state.categoryLoadingStates,
        categoryId: true,
      },
      categoryErrors: {
        ...state.categoryErrors,
        categoryId: null,
      },
    );

    try {
      final response = await ref
          .read(productVariantServiceProvider)
          .getCategoryWiseProductVariants(
            categoryId: categoryId,
            page: 1,
            perPage: 100, // Get all variants for the category
          );

      final variantsList = response['variants'] as List<ProductVariant>? ?? [];

      // Update state with fetched variants
      state = state.copyWith(
        categoryVariants: {
          ...state.categoryVariants,
          categoryId: variantsList,
        },
        categoryLoadingStates: {
          ...state.categoryLoadingStates,
          categoryId: false,
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Error fetching category variants: $error');
      debugPrint(stackTrace.toString());

      state = state.copyWith(
        categoryLoadingStates: {
          ...state.categoryLoadingStates,
          categoryId: false,
        },
        categoryErrors: {
          ...state.categoryErrors,
          categoryId: error.toString(),
        },
      );
    }
  }

  /// Fetch variants for all categories
  Future<void> fetchAllCategoryVariants(List<Category> categories) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Fetch variants for all categories in parallel
      await Future.wait(
        categories.map((category) => fetchCategoryVariants(category.id)),
      );

      state = state.copyWith(isLoading: false);
    } catch (error) {
      debugPrint('Error fetching all category variants: $error');
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  /// Refresh all data
  Future<void> refresh(List<Category> categories) async {
    state = CategoryPageState(); // Reset state
    await fetchAllCategoryVariants(categories);
  }

  /// Get variants for a specific category
  List<ProductVariant>? getCategoryVariants(int categoryId) {
    return state.categoryVariants[categoryId];
  }

  /// Check if a category is loading
  bool isCategoryLoading(int categoryId) {
    return state.categoryLoadingStates[categoryId] ?? false;
  }

  /// Get error for a specific category
  String? getCategoryError(int categoryId) {
    return state.categoryErrors[categoryId];
  }

  /// Clear all data
  void clear() {
    state = CategoryPageState();
  }

  /// Select a category for filtering (null means show all)
  void selectCategory(int? categoryId) {
    if (categoryId == null) {
      // Show all categories
      state = state.copyWith(clearSelectedCategory: true);
    } else {
      // Show only selected category
      state = state.copyWith(selectedCategoryId: categoryId);
    }
  }
}
