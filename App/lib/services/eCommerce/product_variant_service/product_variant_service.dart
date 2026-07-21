import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service for handling product variant API calls
class ProductVariantService {
  final ApiClient _apiClient;
  final HiveService _hiveService;

  ProductVariantService(this._apiClient, this._hiveService);

  /// Get all product variants with optional filters
  Future<Map<String, dynamic>> getProductVariants({
    ProductFilterModel? filterModel,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };

      // Get user's location for delivery radius filtering
      // Priority: 1. Selected address (user's active choice)
      //           2. Default address (if no address selected)
      //           3. No location (show all products)
      try {
        var addressToUse = await _hiveService.getSelectedLocationAddress();

        // Fallback to default address if no address is selected
        addressToUse ??= await _hiveService.getDefaultAddress();

        if (addressToUse != null &&
            addressToUse.latitude != null &&
            addressToUse.latitude!.isNotEmpty &&
            addressToUse.longitude != null &&
            addressToUse.longitude!.isNotEmpty) {
          queryParams['latitude'] = addressToUse.latitude;
          queryParams['longitude'] = addressToUse.longitude;
          queryParams['address_type'] = addressToUse.addressType;
          print(
              '🗺️ Fetching variants with location: lat=${addressToUse.latitude}, lng=${addressToUse.longitude}');
        } else {
          print(
              '⚠️ Fetching variants WITHOUT location filter (no coordinates)');
        }
      } catch (addressError) {
        print('⚠️ Error getting address: $addressError');
        print('⚠️ Fetching variants WITHOUT location filter');
      }

      if (filterModel != null) {
        if (filterModel.categoryId != null) {
          queryParams['category_id'] = filterModel.categoryId;
        }
        if (filterModel.shopId != null) {
          queryParams['shop_id'] = filterModel.shopId;
        }
        if (filterModel.brandId != null) {
          queryParams['brand_id'] = filterModel.brandId;
        }
        if (filterModel.minPrice != null) {
          queryParams['min_price'] = filterModel.minPrice;
        }
        if (filterModel.maxPrice != null) {
          queryParams['max_price'] = filterModel.maxPrice;
        }
        if (filterModel.rating != null) {
          queryParams['rating'] = filterModel.rating;
        }
        if (filterModel.search != null && filterModel.search!.isNotEmpty) {
          queryParams['search'] = filterModel.search;
        }
        if (filterModel.sortType != null && filterModel.sortType!.isNotEmpty) {
          queryParams['sort_by'] = filterModel.sortType;
        }
        if (filterModel.variantIds != null &&
            filterModel.variantIds!.isNotEmpty) {
          // Pass array of IDs
          for (var i = 0; i < filterModel.variantIds!.length; i++) {
            queryParams['variant_ids[$i]'] = filterModel.variantIds![i];
          }
        }
        if (filterModel.productIds != null &&
            filterModel.productIds!.isNotEmpty) {
          for (var i = 0; i < filterModel.productIds!.length; i++) {
            queryParams['product_ids[$i]'] = filterModel.productIds![i];
          }
        }
        if (filterModel.priceCategoryId != null) {
          queryParams['price_category_id'] = filterModel.priceCategoryId;
        }
      }

      final response = await _apiClient.get(
        AppConstants.getProductVariants,
        query: queryParams,
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        final data = response.data['data'];
        final List<ProductVariant> variants = (data['variants'] as List)
            .map((json) => ProductVariant.fromMap(json))
            .toList();

        return {
          'variants': variants,
          'pagination': {
            'current_page': page,
            'last_page': (data['total'] / perPage).ceil(),
            'per_page': perPage,
            'total': data['total'],
          },
        };
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load variants');
      }
    } catch (e) {
      throw Exception('Failed to fetch product variants: $e');
    }
  }

  /// Get category-wise product variants
  Future<Map<String, dynamic>> getCategoryWiseProductVariants({
    required int categoryId,
    int page = 1,
    int perPage = 20,
    String? sortBy,
  }) async {
    final filterModel = ProductFilterModel(
      categoryId: categoryId,
      sortType: sortBy,
    );

    return await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
    );
  }

  /// Get shop-wise product variants
  Future<Map<String, dynamic>> getShopProductVariants({
    required int shopId,
    int page = 1,
    int perPage = 20,
  }) async {
    final filterModel = ProductFilterModel(shopId: shopId);

    return await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
    );
  }

  /// Get product variant details by ID
  Future<ProductVariant> getProductVariantDetails(int variantId) async {
    try {
      final queryParams = <String, dynamic>{'id': variantId};

      // Get user's location for delivery window calculation
      final selectedAddress = await _hiveService.getSelectedLocationAddress();
      final defaultAddress = await _hiveService.getDefaultAddress();
      final addressToUse = selectedAddress ?? defaultAddress;

      if (addressToUse != null &&
          addressToUse.latitude != null &&
          addressToUse.latitude!.isNotEmpty &&
          addressToUse.longitude != null &&
          addressToUse.longitude!.isNotEmpty) {
        queryParams['latitude'] = addressToUse.latitude;
        queryParams['longitude'] = addressToUse.longitude;
        queryParams['address_type'] = addressToUse.addressType;
      }

      final response = await _apiClient.get(
        AppConstants.getProductVariantDetails,
        query: queryParams,
      );

      if (response.statusCode == 200) {
        // The API returns {message: "...", data: {product: {...}, related_products: [...]}}
        // We want the 'product' from the data
        return ProductVariant.fromMap(response.data['data']['product']);
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to load variant details');
      }
    } catch (e) {
      throw Exception('Failed to fetch variant details: $e');
    }
  }

  /// Add or remove product variant from favorites
  Future<Map<String, dynamic>> toggleFavorite(int variantId) async {
    try {
      final response = await _apiClient.post(
        AppConstants.productVariantFavoriteAddRemoveUrl,
        data: {'variant_id': variantId},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return {
          'is_favorite': response.data['data']['is_favorite'],
          'message': response.data['message'],
        };
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to update favorite');
      }
    } catch (e) {
      throw Exception('Failed to toggle favorite: $e');
    }
  }

  /// Get user's favorite product variants
  Future<Map<String, dynamic>> getFavoriteVariants({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };

      // Get user's location for delivery radius filtering
      try {
        var addressToUse = await _hiveService.getSelectedLocationAddress();
        addressToUse ??= await _hiveService.getDefaultAddress();

        if (addressToUse != null &&
            addressToUse.latitude != null &&
            addressToUse.latitude!.isNotEmpty &&
            addressToUse.longitude != null &&
            addressToUse.longitude!.isNotEmpty) {
          queryParams['latitude'] = addressToUse.latitude;
          queryParams['longitude'] = addressToUse.longitude;
          queryParams['address_type'] = addressToUse.addressType;
        }
      } catch (addressError) {
        print('⚠️ Error getting address for favorites: $addressError');
      }

      final response = await _apiClient.get(
        AppConstants.getFavoriteProductVariants,
        query: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final List<ProductVariant> variants = (data['data'] as List)
            .map((json) => ProductVariant.fromMap(json))
            .toList();

        return {
          'variants': variants,
          'pagination': {
            'current_page': data['current_page'],
            'last_page': data['last_page'],
            'per_page': data['per_page'],
            'total': data['total'],
          },
        };
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to load favorite variants');
      }
    } catch (e) {
      throw Exception('Failed to fetch favorite variants: $e');
    }
  }

  /// Add review for product variant
  Future<Map<String, dynamic>> addReview({
    required int variantId,
    required int rating,
    required String comment,
  }) async {
    try {
      final response = await _apiClient.post(
        AppConstants.addProductVariantReview,
        data: {
          'product_variant_id': variantId,
          'rating': rating,
          'comment': comment,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return {
          'success': true,
          'message': response.data['message'],
          'review': response.data['data'],
        };
      } else {
        throw Exception(response.data['message'] ?? 'Failed to add review');
      }
    } catch (e) {
      throw Exception('Failed to submit review: $e');
    }
  }

  /// Get reviews for a product variant
  Future<Map<String, dynamic>> getVariantReviews({
    required int variantId,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final response = await _apiClient.get(
        '${AppConstants.getProductVariantReviews}/$variantId',
        query: {
          'page': page,
          'per_page': perPage,
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        return {
          'reviews': data['data'],
          'pagination': {
            'current_page': data['current_page'],
            'last_page': data['last_page'],
            'per_page': data['per_page'],
            'total': data['total'],
          },
        };
      } else {
        throw Exception(response.data['message'] ?? 'Failed to load reviews');
      }
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }

  /// Search product variants
  Future<Map<String, dynamic>> searchVariants({
    required String searchQuery,
    int page = 1,
    int perPage = 20,
  }) async {
    final filterModel = ProductFilterModel(search: searchQuery);

    return await getProductVariants(
      filterModel: filterModel,
      page: page,
      perPage: perPage,
    );
  }

  /// Get new product variants
  Future<Map<String, dynamic>> getNewVariants({
    int page = 1,
    int perPage = 20,
  }) async {
    // For new variants, we can add a filter in the future if needed
    return await getProductVariants(
      page: page,
      perPage: perPage,
    );
  }
}

/// Provider for ProductVariantService
final productVariantServiceProvider = Provider<ProductVariantService>((ref) {
  return ProductVariantService(
    ref.read(apiClientProvider),
    ref.read(hiveServiceProvider),
  );
});
