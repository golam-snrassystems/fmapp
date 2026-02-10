import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/services/eCommerce/product_variant_service/product_variant_service.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';

/// Provider for ProductVariantService
final productVariantServiceProvider = Provider<ProductVariantService>((ref) {
  return ProductVariantService(
    ref.read(apiClientProvider),
    ref.read(hiveServiceProvider),
  );
});

/// State Notifier Provider for managing product variants state
final productVariantControllerProvider =
    StateNotifierProvider<ProductVariantController, bool>(
        (ref) => ProductVariantController(ref));

/// Controller for managing product variants
class ProductVariantController extends StateNotifier<bool> {
  final Ref ref;
  ProductVariantController(this.ref) : super(false);

  List<ProductVariant> _variants = [];
  List<ProductVariant> get variants => _variants;

  List<ProductVariant> _favoriteVariants = [];
  List<ProductVariant> get favoriteVariants => _favoriteVariants;

  int? _total;
  int? get total => _total;

  int? _currentPage;
  int? get currentPage => _currentPage;

  int? _lastPage;
  int? get lastPage => _lastPage;

  /// Get product variants with optional filters
  Future<void> getProductVariants({
    ProductFilterModel? filterModel,
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    try {
      state = true;
      final response =
          await ref.read(productVariantServiceProvider).getProductVariants(
                filterModel: filterModel,
                page: page,
                perPage: perPage,
              );

      final variants = response['variants'] as List<ProductVariant>;
      final pagination = response['pagination'] as Map<String, dynamic>;

      if (isPagination) {
        _variants.addAll(variants);
      } else {
        _variants = variants;
      }

      _total = pagination['total'];
      _currentPage = pagination['current_page'];
      _lastPage = pagination['last_page'];

      state = false;
    } catch (error) {
      debugPrint('Error fetching product variants: $error');
      state = false;
      rethrow;
    }
  }

  /// Get category-wise product variants
  Future<void> getCategoryWiseProductVariants({
    required int categoryId,
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
    String? sortBy,
    String? search,
  }) async {
    final filterModel = ProductFilterModel(
      categoryId: categoryId,
      sortType: sortBy,
      search: search,
    );

    await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
      isPagination: isPagination,
    );
  }

  /// Get shop-wise product variants
  Future<void> getShopProductVariants({
    required int shopId,
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    final filterModel = ProductFilterModel(shopId: shopId);

    await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
      isPagination: isPagination,
    );
  }

  /// Search product variants
  Future<void> searchVariants({
    required String searchQuery,
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    final filterModel = ProductFilterModel(search: searchQuery);

    await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
      isPagination: isPagination,
    );
  }

  /// Get new product variants
  Future<void> getNewVariants({
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    // For new variants, call without specific filter
    await getProductVariants(
      page: page,
      perPage: perPage,
      isPagination: isPagination,
    );
  }

  /// Get ad products by variant IDs and product IDs
  Future<void> getAdProducts({
    List<int>? variantIds,
    List<int>? productIds,
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    final filterModel = ProductFilterModel(
      variantIds: variantIds,
      productIds: productIds,
    );

    await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
      isPagination: isPagination,
    );
  }

  /// Toggle favorite status for a product variant
  Future<CommonResponse> toggleFavorite({
    required int variantId,
  }) async {
    try {
      final response = await ref
          .read(productVariantServiceProvider)
          .toggleFavorite(variantId);

      // Update the variant in the local list
      final variantIndex = _variants.indexWhere((v) => v.id == variantId);
      if (variantIndex != -1) {
        _variants[variantIndex] = _variants[variantIndex].copyWith(
          isFavorite: response['is_favorite'],
        );
      }

      // Update favorite variants list
      if (response['is_favorite']) {
        // Add to favorites if not already there
        if (!_favoriteVariants.any((v) => v.id == variantId)) {
          final variant = _variants.firstWhere((v) => v.id == variantId);
          _favoriteVariants.add(variant);
        }
      } else {
        // Remove from favorites
        _favoriteVariants.removeWhere((v) => v.id == variantId);
      }

      return CommonResponse(
        isSuccess: true,
        message: response['message'],
      );
    } catch (error) {
      debugPrint('Error toggling favorite: $error');
      return CommonResponse(
        isSuccess: false,
        message: error.toString(),
      );
    }
  }

  /// Get user's favorite product variants
  Future<CommonResponse> getFavoriteVariants({
    int page = 1,
    int perPage = 20,
    bool isPagination = false,
  }) async {
    try {
      state = true;
      final response =
          await ref.read(productVariantServiceProvider).getFavoriteVariants(
                page: page,
                perPage: perPage,
              );

      final variants = response['variants'] as List<ProductVariant>;
      final pagination = response['pagination'] as Map<String, dynamic>;

      if (isPagination) {
        _favoriteVariants.addAll(variants);
      } else {
        _favoriteVariants = variants;
      }

      _total = pagination['total'];
      _currentPage = pagination['current_page'];
      _lastPage = pagination['last_page'];

      state = false;
      return CommonResponse(isSuccess: true, message: 'Favorites loaded');
    } catch (error) {
      debugPrint('Error fetching favorite variants: $error');
      state = false;
      return CommonResponse(
        isSuccess: false,
        message: error.toString(),
      );
    }
  }

  /// Add review for a product variant
  Future<CommonResponse> addReview({
    required int variantId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await ref.read(productVariantServiceProvider).addReview(
            variantId: variantId,
            rating: rating,
            comment: comment,
          );

      return CommonResponse(
        isSuccess: response['success'],
        message: response['message'],
      );
    } catch (error) {
      debugPrint('Error adding review: $error');
      return CommonResponse(
        isSuccess: false,
        message: error.toString(),
      );
    }
  }

  /// Set search results manually (for custom search APIs)
  void setSearchResults({
    required List<ProductVariant> variants,
    required int total,
    int? currentPage,
    int? lastPage,
  }) {
    _variants = variants;
    _total = total;
    _currentPage = currentPage;
    _lastPage = lastPage;
    state = false;
  }

  /// Add search results to existing variants (for pagination)
  void addSearchResults({
    required List<ProductVariant> variants,
    required int total,
    int? currentPage,
    int? lastPage,
  }) {
    _variants.addAll(variants);
    _total = total;
    _currentPage = currentPage;
    _lastPage = lastPage;
    state = false;
  }

  /// Clear variants list
  void clearVariants() {
    _variants = [];
    _total = null;
    _currentPage = null;
    _lastPage = null;
  }
}

/// Family provider for getting a specific product variant details
final productVariantDetailsProvider = FutureProvider.family
    .autoDispose<ProductVariant, int>((ref, variantId) async {
  try {
    return await ref
        .read(productVariantServiceProvider)
        .getProductVariantDetails(variantId);
  } catch (error) {
    debugPrint('Error fetching variant details: $error');
    rethrow;
  }
});

/// Family provider for getting variant reviews
final productVariantReviewsProvider = FutureProvider.family
    .autoDispose<Map<String, dynamic>, int>((ref, variantId) async {
  try {
    return await ref
        .read(productVariantServiceProvider)
        .getVariantReviews(variantId: variantId);
  } catch (error) {
    debugPrint('Error fetching variant reviews: $error');
    rethrow;
  }
});
