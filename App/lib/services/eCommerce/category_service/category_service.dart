import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/base/eCommerce/category_provider_base.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';

class CategoryService implements CategoryProviderBase {
  final Ref ref;
  CategoryService(this.ref);

  @override
  Future<Response> getCategories() async {
    final Map<String, dynamic> queryParams = {};

    // Get location for filtering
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
          debugPrint(
              '🗺️ Fetching categories with location: lat=${selectedAddress.latitude}, lng=${selectedAddress.longitude}');
        }
      } else {
        // For guests, check for location
        final box = Hive.box(AppConstants.userBox);
        final selectedLocationAddress = box.get('selected_location_address');

        if (selectedLocationAddress != null &&
            selectedLocationAddress['latitude'] != null &&
            selectedLocationAddress['longitude'] != null) {
          queryParams['latitude'] = selectedLocationAddress['latitude'];
          queryParams['longitude'] = selectedLocationAddress['longitude'];
          if (selectedLocationAddress['address_type'] != null) {
            queryParams['address_type'] = selectedLocationAddress['address_type'];
          }
          hasLocation = true;
          debugPrint(
              '🗺️ Fetching categories with guest location: lat=${selectedLocationAddress['latitude']}, lng=${selectedLocationAddress['longitude']}');
        } else {
          final guestLocation = box.get('guest_location');

          if (guestLocation != null &&
              guestLocation['latitude'] != null &&
              guestLocation['longitude'] != null) {
            queryParams['latitude'] = guestLocation['latitude'];
            queryParams['longitude'] = guestLocation['longitude'];
            hasLocation = true;
            debugPrint(
                '🗺️ Fetching categories with guest saved location: lat=${guestLocation['latitude']}, lng=${guestLocation['longitude']}');
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error getting location for categories: $e');
    }

    // If no location, return empty categories
    if (!hasLocation) {
      debugPrint('⚠️ NO LOCATION SET - Returning empty categories');
      return Response(
        requestOptions: RequestOptions(path: AppConstants.getCategories),
        data: {
          'message': 'No location set',
          'data': {
            'categories': [],
          }
        },
        statusCode: 200,
      );
    }

    final response = await ref
        .read(apiClientProvider)
        .get(AppConstants.getCategories, query: queryParams);
    return response;
  }

  @override
  Future<Response> getSubCategories({required int id}) {
    final response = ref
        .read(apiClientProvider)
        .get(AppConstants.getSubCategories, query: {'category_id': id});
    return response;
  }
}

final categoryServiceProvider = Provider((ref) => CategoryService(ref));
