import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/models/eCommerce/product/product.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';

/// Provider for category products controller
final categoryProductsControllerProvider =
    StateNotifierProvider<CategoryProductsController, Map<int, AsyncValue<List<Product>>>>(
  (ref) => CategoryProductsController(ref),
);

/// Controller to manage products for each category
/// Handles expansion state and product fetching per category
class CategoryProductsController extends StateNotifier<Map<int, AsyncValue<List<Product>>>> {
  final Ref ref;
  
  /// Set of expanded category IDs
  final Set<int> _expandedCategories = {};
  
  CategoryProductsController(this.ref) : super({});

  /// Check if a category is expanded
  bool isExpanded(int categoryId) => _expandedCategories.contains(categoryId);

  /// Toggle expansion state of a category
  /// Fetches products if expanding for the first time
  Future<void> toggleExpansion(int categoryId) async {
    if (_expandedCategories.contains(categoryId)) {
      // Collapse
      _expandedCategories.remove(categoryId);
      state = {...state}; // Trigger rebuild
    } else {
      // Expand
      _expandedCategories.add(categoryId);
      
      // Fetch products if not already loaded
      if (!state.containsKey(categoryId)) {
        await fetchCategoryProducts(categoryId);
      }
      
      state = {...state}; // Trigger rebuild
    }
  }

  /// Fetch parent products for a category
  /// Loads up to 6 products from the category
  Future<void> fetchCategoryProducts(int categoryId, {int limit = 6}) async {
    // Set loading state
    state = {
      ...state,
      categoryId: const AsyncValue.loading(),
    };

    try {
      final productFilterModel = ProductFilterModel(
        categoryId: categoryId,
        page: 1,
        perPage: limit,
      );

      final response = await ref
          .read(productServiceProvider)
          .getCategoryWiseProducts(productFilterModel: productFilterModel);

      final List<dynamic> data = response.data['data']['products'];
      
      // Convert to Product model
      List<Product> products = data.map((json) => Product.fromMap(json)).toList();

      // Update state with loaded products
      state = {
        ...state,
        categoryId: AsyncValue.data(products),
      };
    } catch (error, stackTrace) {
      debugPrint('Error fetching category products: $error');
      debugPrint(stackTrace.toString());
      
      // Update state with error
      state = {
        ...state,
        categoryId: AsyncValue.error(error, stackTrace),
      };
    }
  }

  /// Get products for a specific category
  List<Product>? getCategoryProducts(int categoryId) {
    final asyncValue = state[categoryId];
    return asyncValue?.whenOrNull(data: (products) => products);
  }

  /// Check if products are loading for a category
  bool isLoading(int categoryId) {
    final asyncValue = state[categoryId];
    return asyncValue?.isLoading ?? false;
  }

  /// Check if there's an error for a category
  bool hasError(int categoryId) {
    final asyncValue = state[categoryId];
    return asyncValue?.hasError ?? false;
  }

  /// Get error message for a category
  String? getError(int categoryId) {
    final asyncValue = state[categoryId];
    return asyncValue?.whenOrNull(
      error: (error, _) => error.toString(),
    );
  }

  /// Clear products for a category (force refresh)
  void clearCategory(int categoryId) {
    final newState = Map<int, AsyncValue<List<Product>>>.from(state);
    newState.remove(categoryId);
    state = newState;
    _expandedCategories.remove(categoryId);
  }

  /// Clear all categories (for pull-to-refresh)
  void clearAll() {
    state = {};
    _expandedCategories.clear();
  }
}
