import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/base/eCommerce/dashboard_provider_base.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/utils/api_client.dart';

class DashboardService implements DashboardProviderBase {
  final Ref ref;
  DashboardService(this.ref);

  @override
  Future<Response> getDashboardData() async {
    try {
      final Map<String, dynamic> queryParams = {};

      // Get location - either from selected address (logged in) or guest location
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
            // Check pincode first, then fall back to postCode (saved addresses use postCode)
            final pincodeToSend =
                selectedAddress.pincode ?? selectedAddress.postCode;
            if (pincodeToSend != null && pincodeToSend.isNotEmpty) {
              queryParams['pincode'] = pincodeToSend;
            }
            // Send address_line for city name extraction (locality parsing)
            if (selectedAddress.addressLine.isNotEmpty) {
              queryParams['address_line'] = selectedAddress.addressLine;
            }
            // Send area as final fallback for city name
            if (selectedAddress.area != null &&
                selectedAddress.area!.isNotEmpty) {
              queryParams['area'] = selectedAddress.area;
            }
            print(
                '🗺️ Fetching dashboard with selected address: lat=${selectedAddress.latitude}, lng=${selectedAddress.longitude}, pincode=$pincodeToSend, address=${selectedAddress.addressLine}');
          } else {
            print(
                '⚠️ Fetching dashboard WITHOUT location filter (no selected address)');
          }
        } else {
          // For guests, first check for selected_location_address (from address modal)
          // then fall back to guest_location (from manual location permission)
          final box = Hive.box(AppConstants.userBox);
          final selectedLocationAddress = box.get('selected_location_address');

          if (selectedLocationAddress != null &&
              selectedLocationAddress['latitude'] != null &&
              selectedLocationAddress['longitude'] != null) {
            queryParams['latitude'] = selectedLocationAddress['latitude'];
            queryParams['longitude'] = selectedLocationAddress['longitude'];
            if (selectedLocationAddress['pincode'] != null) {
              queryParams['pincode'] = selectedLocationAddress['pincode'];
            }
            print(
                '🗺️ Fetching dashboard with guest selected address: lat=${selectedLocationAddress['latitude']}, lng=${selectedLocationAddress['longitude']}, pincode=${selectedLocationAddress['pincode']}');
          } else {
            // Fall back to guest_location
            final guestLocation = box.get('guest_location');

            if (guestLocation != null &&
                guestLocation['latitude'] != null &&
                guestLocation['longitude'] != null) {
              queryParams['latitude'] = guestLocation['latitude'];
              queryParams['longitude'] = guestLocation['longitude'];
              // Send pincode if available
              if (guestLocation['pincode'] != null) {
                queryParams['pincode'] = guestLocation['pincode'];
              }
              // Send address for city extraction
              if (guestLocation['address'] != null) {
                queryParams['address_line'] = guestLocation['address'];
              }
              // Send area (city) if available
              if (guestLocation['area'] != null &&
                  guestLocation['area'].toString().isNotEmpty) {
                queryParams['area'] = guestLocation['area'];
              }
              print(
                  '🗺️ Fetching dashboard with guest location: lat=${guestLocation['latitude']}, lng=${guestLocation['longitude']}, area=${guestLocation['area']}');
            } else {
              print(
                  '⚠️ Fetching dashboard WITHOUT location filter (no guest location)');
            }
          }
        }
      } catch (addressError) {
        print('⚠️ Error getting location: $addressError');
        print('⚠️ Fetching dashboard WITHOUT location filter');
      }

      final response = await ref
          .read(apiClientProvider)
          .get(AppConstants.getDashboardData, query: queryParams);
      return response;
    } catch (e) {
      print('❌ Dashboard service error: $e');
      rethrow;
    }
  }

  /// Get location parameters as a map for reuse across all endpoints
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
        }
      } else {
        // For guests, first check for selected_location_address (from address modal)
        // then fall back to guest_location (from manual location permission)
        final box = Hive.box(AppConstants.userBox);
        final selectedLocationAddress = box.get('selected_location_address');

        if (selectedLocationAddress != null &&
            selectedLocationAddress['latitude'] != null &&
            selectedLocationAddress['longitude'] != null) {
          queryParams['latitude'] = selectedLocationAddress['latitude'];
          queryParams['longitude'] = selectedLocationAddress['longitude'];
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
    } catch (addressError) {
      print('⚠️ Error getting location: $addressError');
    }

    return queryParams;
  }

  Future<Response> getBanners() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeBanners, query: queryParams);
  }

  Future<Response> getCategories() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeCategories, query: queryParams);
  }

  Future<Response> getPopularProducts() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomePopularProducts, query: queryParams);
  }

  Future<Response> getAds() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeAds, query: queryParams);
  }

  Future<Response> getFlashSales() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeFlashSales, query: queryParams);
  }

  Future<Response> getSpecialCategories() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeSpecialCategories, query: queryParams);
  }

  Future<Response> getStorySections() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeStorySections, query: queryParams);
  }

  Future<Response> getDeliveryInfo() async {
    final queryParams = _getLocationParams();
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeDeliveryInfo, query: queryParams);
  }

  /// Get available delivery windows for cart dropdown
  Future<Response> getDeliveryWindows({int bufferMinutes = 30}) async {
    return await ref.read(apiClientProvider).get(
      AppConstants.getDeliveryWindows,
      query: {'buffer_minutes': bufferMinutes},
    );
  }
}

final dashboardServiceProvider = Provider((ref) => DashboardService(ref));
