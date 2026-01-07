import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/common/common_response.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/models/eCommerce/product/product.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart'
    as product_details;
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';
import 'package:fishmongers/utils/request_handler.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

import '../../../models/eCommerce/product/filter.dart';

final selectedColorPriceProvider = StateProvider<double>((ref) => 0);
final selectedSizePriceProvider = StateProvider<double>((ref) => 0);

final productControllerProvider =
    StateNotifierProvider<ProductController, bool>(
        (ref) => ProductController(ref));

class ProductController extends StateNotifier<bool> {
  final Ref ref;
  ProductController(this.ref) : super(false);

  int? _total;
  int? get total => _total;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<Product> _favoriteProducts = [];
  List<Product> get favoriteProducts => _favoriteProducts;

  Filters? _filter;
  Filters? get filter => _filter;
  Future<void> getCategoryWiseProducts({
    required ProductFilterModel productFilterModel,
    required bool isPagination,
  }) async {
    try {
      state = true;
      final response = await ref
          .read(productServiceProvider)
          .getCategoryWiseProducts(productFilterModel: productFilterModel);
      _total = response.data['data']['total'];
      List<dynamic> productData = response.data['data']['variants'];
      _filter = Filters.fromMap(response.data['data']['filters']);
      if (isPagination) {
        _products.addAll(
            productData.map((product) => Product.fromMap(product)).toList());
      } else {
        _products =
            productData.map((product) => Product.fromMap(product)).toList();
      }

      state = false;
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      rethrow;
    }
  }

  Future<CommonResponse> favoriteProductAddRemove({
    required int productId,
  }) async {
    try {
      final response = await ref
          .read(productServiceProvider)
          .favoriteProductAddRemove(productId: productId);
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint(error.toString());
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }

  Future<CommonResponse> getFavoriteProducts() async {
    try {
      state = true;
      final response =
          await ref.read(productServiceProvider).getFavoriteProducts();
      List<dynamic> favoriteProductsData = response.data['data']['products'];
      _favoriteProducts = favoriteProductsData
          .map((product) => Product.fromMap(product))
          .toList();
      state = false;
      return CommonResponse(isSuccess: true, message: response.data['message']);
    } catch (error) {
      debugPrint(error.toString());
      state = false;
      return CommonResponse(isSuccess: false, message: error.toString());
    }
  }
}

final productDetailsControllerProvider = StateNotifierProvider.family
    .autoDispose<ProductDetailsController,
        AsyncValue<product_details.ProductDetails>, int>((ref, productId) {
  final controller = ProductDetailsController(ref);
  controller.getProductDetails(productId: productId);
  return controller;
});

class ProductDetailsController
    extends StateNotifier<AsyncValue<product_details.ProductDetails>> {
  final Ref ref;
  ProductDetailsController(this.ref) : super(const AsyncLoading());

  Future<void> getProductDetails({required int productId}) async {
    try {
      // Get user location - same approach as ProductVariantService
      double? latitude;
      double? longitude;
      
      try {
        final hiveService = ref.read(hiveServiceProvider);
        final isLoggedIn = hiveService.userIsLoggedIn();
        
        if (isLoggedIn) {
          // Use selected location address for logged-in users
          final selectedAddress = await hiveService.getSelectedLocationAddress();
          if (selectedAddress != null &&
              selectedAddress.latitude != null &&
              selectedAddress.latitude!.isNotEmpty &&
              selectedAddress.longitude != null &&
              selectedAddress.longitude!.isNotEmpty) {
            latitude = double.tryParse(selectedAddress.latitude!);
            longitude = double.tryParse(selectedAddress.longitude!);
          } else {
            // Fallback to default address
            final defaultAddress = await hiveService.getDefaultAddress();
            if (defaultAddress != null) {
              latitude = double.tryParse(defaultAddress.latitude ?? '');
              longitude = double.tryParse(defaultAddress.longitude ?? '');
            }
          }
        } else {
          // Guest user - get guest location from Hive
          final box = Hive.box(AppConstants.userBox);
          final guestLocation = box.get('guest_location');
          
          if (guestLocation != null &&
              guestLocation['latitude'] != null &&
              guestLocation['longitude'] != null) {
            latitude = double.tryParse(guestLocation['latitude'].toString());
            longitude = double.tryParse(guestLocation['longitude'].toString());
          }
        }
      } catch (addressError) {
        debugPrint('⚠️ Error getting location: $addressError');
      }
      
      print('🗺️ Product Details - Coordinates for API call:');
      print('   latitude: $latitude');
      print('   longitude: $longitude');
      
      final response = await ref
          .read(productServiceProvider)
          .getProductDetails(
            productId: productId,
            latitude: latitude,
            longitude: longitude,
          );
      final productData = response.data['data'];
      state = AsyncData(product_details.ProductDetails.fromMap(productData));
    } catch (error, stackTrace) {
      debugPrint(error.toString());
      state = AsyncError(
          error is DioException ? ApiInterceptors.handleError(error) : error,
          stackTrace);
      rethrow;
    }
  }
}
