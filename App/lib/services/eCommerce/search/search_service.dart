import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Service for handling search-related API calls
class SearchService {
  final ApiClient _apiClient;
  final HiveService _hiveService;

  SearchService(this._apiClient, this._hiveService);

  /// Get search suggestions (latest searched + random variants)
  Future<Map<String, dynamic>> getSearchSuggestions() async {
    try {
      final queryParams = <String, dynamic>{};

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
        print('⚠️ Error getting address for search suggestions: $addressError');
      }

      final response = await _apiClient.get(
        AppConstants.searchSuggestions,
        query: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        final data = response.data['data'];

        final List<ProductVariant> latestSearched =
            (data['latest_searched'] as List? ?? [])
                .map((json) => ProductVariant.fromMap(json))
                .toList();

        final List<ProductVariant> randomVariants =
            (data['random_variants'] as List? ?? [])
                .map((json) => ProductVariant.fromMap(json))
                .toList();

        return {
          'latest_searched': latestSearched,
          'random_variants': randomVariants,
        };
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to load search suggestions');
      }
    } catch (e) {
      throw Exception('Failed to fetch search suggestions: $e');
    }
  }

  /// Track product variant view for search history
  Future<bool> trackVariantView(int variantId) async {
    try {
      final response = await _apiClient.post(
        AppConstants.trackSearch,
        data: {'product_variant_id': variantId},
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        return response.data['data']['tracked'] ?? false;
      } else {
        // Don't throw error for tracking failures, just log it
        print('⚠️ Failed to track variant view: ${response.data['message']}');
        return false;
      }
    } catch (e) {
      // Don't throw error for tracking failures, just log it
      print('⚠️ Error tracking variant view: $e');
      return false;
    }
  }

  /// Search variants within a specific category with fuzzy matching
  Future<Map<String, dynamic>> searchCategoryVariants({
    required int categoryId,
    String? query,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      print('🔍 Searching category $categoryId with query: "$query"');

      final queryParams = <String, dynamic>{
        'category_id': categoryId,
        'page': page,
        'per_page': perPage,
      };

      if (query != null && query.isNotEmpty) {
        queryParams['query'] = query;
        print('✅ Query parameter added: $query');
      } else {
        print('⚠️ Query is null or empty');
      }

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
        print('⚠️ Error getting address for category search: $addressError');
      }

      final response = await _apiClient.get(
        AppConstants.searchCategoryVariants,
        query: queryParams,
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        final data = response.data['data'];

        final List<ProductVariant> variants = (data['variants'] as List? ?? [])
            .map((json) => ProductVariant.fromMap(json))
            .toList();

        return {
          'variants': variants,
          'total': data['total'] ?? 0,
          'current_page': data['current_page'] ?? 1,
          'per_page': data['per_page'] ?? 20,
          'last_page': data['last_page'] ?? 1,
        };
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to search category variants');
      }
    } catch (e) {
      throw Exception('Failed to search category variants: $e');
    }
  }

  /// Real-time search across all deliverable variants
  Future<Map<String, dynamic>> searchVariants({
    required String query,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      print('🔍 Searching all variants with query: "$query"');

      final queryParams = <String, dynamic>{
        'query': query,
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
        print('⚠️ Error getting address for search: $addressError');
      }

      final response = await _apiClient.get(
        AppConstants.search,
        query: queryParams,
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        final data = response.data['data'];

        final List<ProductVariant> variants = (data['variants'] as List? ?? [])
            .map((json) => ProductVariant.fromMap(json))
            .toList();

        return {
          'variants': variants,
          'total': data['total'] ?? 0,
          'current_page': data['current_page'] ?? 1,
          'per_page': data['per_page'] ?? 50,
          'last_page': data['last_page'] ?? 1,
        };
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to search variants');
      }
    } catch (e) {
      throw Exception('Failed to search variants: $e');
    }
  }

  /// Clear user's search history
  /// Load more random products with excluded IDs for pagination
  Future<Map<String, dynamic>> loadMoreRandomProducts(
      List<int> excludedIds) async {
    try {
      final queryParams = <String, dynamic>{
        'excluded_ids': excludedIds.join(','),
      };

      // Add location if available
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
        print('⚠️ Error getting address for load more: $addressError');
      }

      final response = await _apiClient.get(
        AppConstants.searchSuggestions,
        query: queryParams.isNotEmpty ? queryParams : null,
      );

      final data = response.data['data'];

      return {
        'random_variants': (data['random_variants'] as List)
            .map((json) => ProductVariant.fromMap(json))
            .toList(),
      };
    } catch (e) {
      print('⚠️ Error loading more random products: $e');
      throw Exception('Failed to load more products: $e');
    }
  }

  /// Clear search history
  Future<bool> clearSearchHistory() async {
    try {
      final response = await _apiClient.delete(
        AppConstants.clearSearchHistory,
      );

      if (response.statusCode == 200 && response.data['message'] != null) {
        return true;
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to clear search history');
      }
    } catch (e) {
      throw Exception('Failed to clear search history: $e');
    }
  }
}

/// Provider for SearchService
final searchServiceProvider = Provider<SearchService>((ref) {
  return SearchService(
    ref.read(apiClientProvider),
    ref.read(hiveServiceProvider),
  );
});
