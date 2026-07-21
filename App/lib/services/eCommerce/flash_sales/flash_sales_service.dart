import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/base/eCommerce/flash_sales_provider_base.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';

final flashSalesServiceProvider = Provider((ref) => FlashSalesService(ref));

class FlashSalesService extends FlashSalesProviderBase {
  final Ref ref;
  FlashSalesService(this.ref);

  Map<String, dynamic> _getLocationParams() {
    final Map<String, dynamic> queryParams = {};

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
        }
      } else {
        // For guests, first check for selected_location_address (from address modal)
        final box = Hive.box(AppConstants.userBox);
        final selectedLocationAddress = box.get('selected_location_address');

        if (selectedLocationAddress != null &&
            selectedLocationAddress['latitude'] != null &&
            selectedLocationAddress['longitude'] != null) {
          queryParams['latitude'] = selectedLocationAddress['latitude'];
          queryParams['longitude'] = selectedLocationAddress['longitude'];
          if (selectedLocationAddress['address_type'] != null) {
            queryParams['address_type'] =
                selectedLocationAddress['address_type'];
          }
        } else {
          // Fall back to guest_location
          final guestLocation = box.get('guest_location');

          if (guestLocation != null &&
              guestLocation['latitude'] != null &&
              guestLocation['longitude'] != null) {
            queryParams['latitude'] = guestLocation['latitude'];
            queryParams['longitude'] = guestLocation['longitude'];
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting location for flash sales: $e');
    }

    return queryParams;
  }

  @override
  Future<Response> getFlashSalesDetail({required int id}) async {
    final response = await ref.read(apiClientProvider).get(
          "${AppConstants.flashSaleDetails}/$id",
          query: _getLocationParams(),
        );
    return response;
  }

  @override
  Future<Response> getFlashSalesList() async {
    final locationParams = _getLocationParams();

    // If no location found, return empty result instead of calling API
    if (locationParams.isEmpty) {
      debugPrint('⚠️ NO LOCATION SET - Skipping flash sales API call');
      return Response(
        requestOptions: RequestOptions(path: AppConstants.flashSales),
        data: {
          'message': 'No location set',
          'data': {
            'incoming_flash_sale': [],
            'running_flash_sale': [],
          }
        },
        statusCode: 200,
      );
    }

    final response = await ref.read(apiClientProvider).get(
          AppConstants.flashSales,
          query: locationParams,
        );
    debugPrint("responseall ${response.data["data"]}");
    return response;
  }
}
