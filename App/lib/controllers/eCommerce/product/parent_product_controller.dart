import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/product/parent_product_response.dart';
import 'package:fishmongers/models/eCommerce/product/preference_category_group.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';

/// Provider for parent product details
final parentProductControllerProvider = StateNotifierProvider.family
    .autoDispose<ParentProductController, AsyncValue<ParentProductResponse>, int>(
  (ref, productId) {
    final controller = ParentProductController(ref);
    controller.fetchParentProduct(productId);
    return controller;
  },
);

/// Controller to fetch and manage parent product with its variants
class ParentProductController
    extends StateNotifier<AsyncValue<ParentProductResponse>> {
  final Ref ref;

  ParentProductController(this.ref) : super(const AsyncValue.loading());

  /// Fetch parent product details with all variants
  Future<void> fetchParentProduct(int productId) async {
    try {
      state = const AsyncValue.loading();

      // Get user location for filtering
      final selectedAddress = ref.read(selectedLocationAddress);
      final double? latitude = selectedAddress?.latitude != null 
          ? double.tryParse(selectedAddress!.latitude!) 
          : null;
      final double? longitude = selectedAddress?.longitude != null 
          ? double.tryParse(selectedAddress!.longitude!) 
          : null;

      final response = await ref
          .read(productServiceProvider)
          .getProductVariantsByParent(
            productId: productId,
            latitude: latitude,
            longitude: longitude,
          );

      final parentProduct =
          ParentProductResponse.fromMap(response.data['data']);

      // Fetch preference categories with location filtering
      List<PreferenceCategoryGroup> preferenceCategoryGroups = [];
      try {
        final preferenceCategoriesResponse = await ref
            .read(productServiceProvider)
            .getPreferenceCategories(
              productId: productId,
              latitude: latitude,
              longitude: longitude,
            );

        if (preferenceCategoriesResponse.statusCode == 200 &&
            preferenceCategoriesResponse.data['groups'] != null) {
          preferenceCategoryGroups =
              (preferenceCategoriesResponse.data['groups'] as List<dynamic>)
                  .map((groupJson) =>
                      PreferenceCategoryGroup.fromJson(groupJson))
                  .toList();
        }
      } catch (e) {
        // If preference categories fail, just log and continue
        debugPrint('Failed to fetch preference categories: $e');
      }

      // Create updated response with preference categories
      final updatedResponse = ParentProductResponse(
        product: parentProduct.product,
        variants: parentProduct.variants,
        similarProducts: parentProduct.similarProducts,
        recipes: parentProduct.recipes,
        preferenceCategoryGroups: preferenceCategoryGroups,
      );

      state = AsyncValue.data(updatedResponse);
    } catch (error, stackTrace) {
      debugPrint('Error fetching parent product: $error');
      debugPrint(stackTrace.toString());
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
