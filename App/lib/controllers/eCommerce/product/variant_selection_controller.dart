import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/product/parent_product_with_variants.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

/// Provider for parent product with all variants
final variantSelectionControllerProvider = StateNotifierProvider.autoDispose
    .family<VariantSelectionController, AsyncValue<ParentProductWithVariants>, int>(
  (ref, parentProductId) {
    final controller = VariantSelectionController(ref, parentProductId);
    controller.fetchParentProductVariants();
    return controller;
  },
);

/// Controller to fetch and manage parent product with all its variants
class VariantSelectionController
    extends StateNotifier<AsyncValue<ParentProductWithVariants>> {
  final Ref ref;
  final int parentProductId;

  VariantSelectionController(this.ref, this.parentProductId)
      : super(const AsyncValue.loading());

  /// Fetch parent product with all variants
  Future<void> fetchParentProductVariants() async {
    try {
      state = const AsyncValue.loading();

      // Get user coordinates for delivery time calculation
      final locationAddress = await ref.read(hiveServiceProvider).getSelectedLocationAddress();
      
      // Parse coordinates from String to double
      double? latitude;
      double? longitude;
      
      if (locationAddress?.latitude != null) {
        latitude = double.tryParse(locationAddress!.latitude.toString());
      }
      if (locationAddress?.longitude != null) {
        longitude = double.tryParse(locationAddress!.longitude.toString());
      }
      
      final response = await ref
          .read(productServiceProvider)
          .getProductVariantsByParent(
            productId: parentProductId,
            latitude: latitude,
            longitude: longitude,
          );

      final data = ParentProductWithVariants.fromMap(response.data['data']);

      state = AsyncValue.data(data);
    } catch (error, stackTrace) {
      debugPrint('Error fetching parent product variants: $error');
      debugPrint(stackTrace.toString());
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
