import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/services/base/eCommerce/shop_provider_base.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ShopService implements ShopProviderBase {
  final Ref ref;
  ShopService(this.ref);
  @override
  Future<Response> getShops(
      {required int page,
      required int perPage,
      bool useLocation = true,
      String? city}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      queryParams['page'] = page;
      queryParams['per_page'] = perPage;

      if (city != null) {
        queryParams['city'] = city;
      }

      // Get location - either from selected address (logged in) or guest location
      if (useLocation && city == null) {
        bool hasLocation = false;
        try {
          final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();

          if (isLoggedIn) {
            // Use selected location address for logged-in users
            final selectedAddress = ref.read(selectedLocationAddress);
            if (selectedAddress != null &&
                selectedAddress.latitude != null &&
                selectedAddress.latitude!.isNotEmpty &&
                selectedAddress.longitude != null &&
                selectedAddress.longitude!.isNotEmpty) {
              queryParams['latitude'] = selectedAddress.latitude;
              queryParams['longitude'] = selectedAddress.longitude;
              queryParams['address_type'] = selectedAddress.addressType;
              hasLocation = true;
              print(
                  '🗺️ Fetching shops with selected address: lat=${selectedAddress.latitude}, lng=${selectedAddress.longitude}');
            }
          } else {
            // For guests, first check for selected_location_address (from address modal)
            // then fall back to guest_location (from manual location permission)
            final box = Hive.box(AppConstants.userBox);
            final selectedLocationAddress =
                box.get('selected_location_address');

            if (selectedLocationAddress != null &&
                selectedLocationAddress['latitude'] != null &&
                selectedLocationAddress['longitude'] != null) {
              queryParams['latitude'] = selectedLocationAddress['latitude'];
              queryParams['longitude'] = selectedLocationAddress['longitude'];
              if (selectedLocationAddress['address_type'] != null) {
                queryParams['address_type'] = selectedLocationAddress['address_type'];
              }
              hasLocation = true;
              print(
                  '🗺️ Fetching shops with guest selected address: lat=${selectedLocationAddress['latitude']}, lng=${selectedLocationAddress['longitude']}');
            } else {
              // Fall back to guest_location
              final guestLocation = box.get('guest_location');

              if (guestLocation != null &&
                  guestLocation['latitude'] != null &&
                  guestLocation['longitude'] != null) {
                queryParams['latitude'] = guestLocation['latitude'];
                queryParams['longitude'] = guestLocation['longitude'];
                hasLocation = true;
                print(
                    '🗺️ Fetching shops with guest location: lat=${guestLocation['latitude']}, lng=${guestLocation['longitude']}');
              }
            }
          }
        } catch (addressError) {
          print('⚠️ Error getting location: $addressError');
        }

        // If no location found and location is required, return empty result
        if (!hasLocation) {
          print(
              '⚠️ NO LOCATION SET - Skipping shops API call (fresh install or no location selected)');
          return Response(
            requestOptions: RequestOptions(path: AppConstants.getShops),
            data: {
              'message': 'No location set',
              'data': {
                'total': 0,
                'shops': [],
              }
            },
            statusCode: 200,
          );
        }
      } else {
        print('📍 Fetching all shops (no location filter)');
      }

      print('📍 Shop API: ${AppConstants.getShops}');
      print('📍 Query params: $queryParams');

      final response = await ref
          .read(apiClientProvider)
          .get(AppConstants.getShops, query: queryParams);

      print('✅ Shops API response: ${response.data}');
      return response;
    } catch (e) {
      print('❌ Shop service error: $e');
      rethrow;
    }
  }

  @override
  Future<Response> getShopDetails({required int shopId}) async {
    final response = await ref
        .read(apiClientProvider)
        .get("${AppConstants.getShops}/$shopId");
    return response;
  }

  @override
  Future<Response> getProducts(
      {required ProductFilterModel productFilterModel}) async {
    final response = await ref.read(apiClientProvider).get(
          AppConstants.getProducts,
          query: productFilterModel.toMap(),
        );
    return response;
  }

  @override
  Future<Response> getShopCategories({required int shopId}) async {
    final Map<String, dynamic> query = {};
    query['shop_id'] = shopId;
    final response = await ref
        .watch(apiClientProvider)
        .get(AppConstants.getShopCategories, query: query);
    return response;
  }

  @override
  Future<Response> getShopReviews(
      {required ProductFilterModel productFilterModel}) async {
    final response = await ref
        .read(apiClientProvider)
        .get(AppConstants.getReviews, query: productFilterModel.toMap());
    return response;
  }

  Future<Response> getGoogleReviews({required String googlePlaceId}) async {
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    final url =
        'https://maps.googleapis.com/maps/api/place/details/json?place_id=$googlePlaceId&fields=reviews&key=$apiKey';

    final response = await Dio().get(url);
    return response;
  }
}

final shopServiceProvider = Provider((ref) => ShopService(ref));
