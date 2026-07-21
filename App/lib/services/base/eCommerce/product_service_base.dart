import 'package:dio/dio.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';

abstract class ProductProviderBase {
  Future<Response> getCategoryWiseProducts(
      {required ProductFilterModel productFilterModel});
  Future<Response> getProductDetails({
    required int productId,
    double? latitude,
    double? longitude,
  });
  Future<Response> favoriteProductAddRemove({required int productId});
  Future<Response> getFavoriteProducts();
  Future<Response> getProductVariantsByParent({
    required int productId,
    double? latitude,
    double? longitude,
  });
}
