import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/models/eCommerce/cart/gift_add_model.dart';
import 'package:fishmongers/services/base/eCommerce/cart_provider_base.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';

class CartService implements CartProviderBase {
  final Ref ref;
  CartService(this.ref);

  @override
  Future<Response> addToCart({
    required AddToCartModel addToCartModel,
    double? latitude,
    double? longitude,
  }) async {
    final data = addToCartModel.toMap();
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;

    final response = await ref.read(apiClientProvider).post(
          AppConstants.addToCart,
          data: data,
        );
    return response;
  }

  @override
  Future<Response> increentQty({
    required int productId, 
    int? productVariantId,
    double? latitude,
    double? longitude,
  }) async {
    final response = await ref
        .read(apiClientProvider)
        .post(AppConstants.incrementQty, data: {
          'product_id': productId,
          'product_variant_id': productVariantId,
          'action': 'increment',
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        });

    return response;
  }

  @override
  Future<Response> decrementQty({
    required int productId, 
    int? productVariantId,
    double? latitude,
    double? longitude,
  }) async {
    final response = await ref
        .read(apiClientProvider)
        .post(AppConstants.decrementQty, data: {
      'product_id': productId,
      'product_variant_id': productVariantId,
      'action': 'decrement',
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
    return response;
  }

  @override
  Future<Response> removeFromCart({
    required int productId, 
    int? productVariantId,
    double? latitude,
    double? longitude,
  }) async {
    final response = await ref
        .read(apiClientProvider)
        .post(
          '${AppConstants.removeFromCart}/remove',
          data: {
            'product_id': productId,
            'product_variant_id': productVariantId,
            if (latitude != null) 'latitude': latitude,
            if (longitude != null) 'longitude': longitude,
          },
        );
    return response;
  }

  @override
  Future<Response> cartSummery({
    required String? couponId,
    required List<int> shopIds,
    int? isBuyNow,
  }) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.cartSummery,
      data: {
        'coupon_code': couponId,
        'shop_ids': shopIds,
        "is_buy_now": isBuyNow
      },
    );
    return response;
  }

  @override
  Future<Response> getAllCarts({double? latitude, double? longitude}) async {
    Map<String, dynamic> query = {};
    if (latitude != null) query['latitude'] = latitude;
    if (longitude != null) query['longitude'] = longitude;

    final response =
        await ref.read(apiClientProvider).get(AppConstants.getAllCarts, query: query);
    return response;
  }

  Future<Response> clearCart() async {
    final response =
        await ref.read(apiClientProvider).delete(AppConstants.clearCart);
    return response;
  }

  @override
  Future<Response> buyNow({
    required int productId,
    required String? couponCode,
    required int quantity,
  }) async {
    final response = await ref.read(apiClientProvider).post(
      AppConstants.buyNow,
      data: {
        'product_id': productId,
        'coupon_code': couponCode,
        'quantity': quantity,
      },
    );
    return response;
  }

  @override
  Future<Response> getAllGifts({required int shopId}) async {
    final response = await ref
        .read(apiClientProvider)
        .get(AppConstants.getAllGifts, query: {'shop_id': shopId});
    return response;
  }

  @override
  Future<Response> addGiftToCart({required GiftAddModel giftAddModel}) async {
    final userInfo = await ref.read(hiveServiceProvider).getUserInfo();
    final response = await ref.read(apiClientProvider).post(
      AppConstants.addGift,
      data: {...giftAddModel.toMap(), 'sender_name': userInfo?.name},
    );
    return response;
  }

  @override
  Future<Response> deleteGiftFromCart({required int giftId}) async {
    final response = await ref
        .read(apiClientProvider)
        .delete(AppConstants.removeGift, query: {
      'cart_id': giftId,
    });

    return response;
  }
}

final cartServiceProvider = Provider((ref) => CartService(ref));
