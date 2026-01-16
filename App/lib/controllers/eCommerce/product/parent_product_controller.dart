import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart'as pd;
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';

/// Provider for parent product details
final parentProductControllerProvider = StateNotifierProvider.family
    .autoDispose<ParentProductController, AsyncValue<pd.ProductDetails>, int>(
  (ref, productId) {
    final controller = ParentProductController(ref);
    controller.fetchParentProduct(productId);
    return controller;
  },
);

/// Controller to fetch and manage parent product with its variants
class ParentProductController
    extends StateNotifier<AsyncValue<pd.ProductDetails>> {
  final Ref ref;

  ParentProductController(this.ref) : super(const AsyncValue.loading());

  /// Fetch parent product details with all variants
  Future<void> fetchParentProduct(int productId) async {
    try {
      state = const AsyncValue.loading();

      final response = await ref
          .read(productServiceProvider)
          .getProductDetails(productId: productId);

      final productDetails =
          pd.ProductDetails.fromMap(response.data[' data']);

      state = AsyncValue.data(productDetails);
    } catch (error, stackTrace) {
      debugPrint('Error fetching parent product: $error');
      debugPrint(stackTrace.toString());
      state = AsyncValue.error(error, stackTrace);
    }
  }
}
