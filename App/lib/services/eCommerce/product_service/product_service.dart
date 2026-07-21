import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/services/base/eCommerce/product_service_base.dart';
import 'package:fishmongers/utils/api_client.dart';

class ProductService implements ProductProviderBase {
  final Ref ref;
  ProductService(this.ref);
  @override
  Future<Response> getCategoryWiseProducts(
      {required ProductFilterModel productFilterModel}) async {
    final response = await ref.read(apiClientProvider).get(
          AppConstants.getCategoryWiseProducts,
          query: productFilterModel.toMap(),
        );
    return response;
  }

  @override
  Future<Response> getProductDetails({
    required int productId,
    double? latitude,
    double? longitude,
  }) async {
    final Map<String, dynamic> queryParams = {"product_id": productId};

    // Add location if provided
    if (latitude != null && longitude != null) {
      queryParams['latitude'] = latitude.toString();
      queryParams['longitude'] = longitude.toString();
    }

    final response = await ref.read(apiClientProvider).get(
          AppConstants.getProductDetails,
          query: queryParams,
        );
    return response;
  }

  @override
  Future<Response> favoriteProductAddRemove({required int productId}) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.productFavoriteAddRemoveUrl,
      data: {'variant_id': productId},
    );
    return response;
  }

  @override
  Future<Response> getFavoriteProducts() async {
    final response =
        await ref.read(apiClientProvider).get(AppConstants.getFavoriteProducts);
    return response;
  }

  @override
  Future<Response> getProductVariantsByParent({
    required int productId,
    double? latitude,
    double? longitude,
  }) async {
    final Map<String, dynamic> queryParams = {'product_id': productId};

    if (latitude != null) queryParams['latitude'] = latitude.toString();
    if (longitude != null) queryParams['longitude'] = longitude.toString();

    final response = await ref.read(apiClientProvider).get(
          AppConstants.getProductVariantsByParent,
          query: queryParams,
        );
    return response;
  }

  Future<Response> getPreferenceCategories({
    required int productId,
    double? latitude,
    double? longitude,
  }) async {
    final Map<String, dynamic> queryParams = {};

    if (latitude != null) queryParams['latitude'] = latitude.toString();
    if (longitude != null) queryParams['longitude'] = longitude.toString();

    final response = await ref.read(apiClientProvider).get(
          '${AppConstants.baseUrl}/preference-categories/$productId',
          query: queryParams.isNotEmpty ? queryParams : null,
        );
    return response;
  }
}

final productServiceProvider = Provider((ref) => ProductService(ref));
