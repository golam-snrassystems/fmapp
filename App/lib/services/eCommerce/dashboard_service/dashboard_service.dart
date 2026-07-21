import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/base/eCommerce/dashboard_provider_base.dart';
import 'package:fishmongers/utils/api_client.dart';

class DashboardService implements DashboardProviderBase {
  final Ref ref;
  DashboardService(this.ref);

  @override
  Future<Response> getDashboardData() async {
    try {
      final queryParams = _getLocationParams();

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
      // Use selected location address provider as the source of truth for everyone
      final selectedAddress = ref.read(selectedLocationAddress);
      
      if (selectedAddress != null &&
          selectedAddress.latitude != null &&
          selectedAddress.latitude!.isNotEmpty &&
          selectedAddress.longitude != null &&
          selectedAddress.longitude!.isNotEmpty) {
        
        queryParams['latitude'] = selectedAddress.latitude;
        queryParams['longitude'] = selectedAddress.longitude;

        final pincodeToSend = selectedAddress.pincode ?? selectedAddress.postCode;
        if (pincodeToSend != null && pincodeToSend.isNotEmpty) {
          queryParams['pincode'] = pincodeToSend;
        }
        if (selectedAddress.addressLine.isNotEmpty) {
          queryParams['address_line'] = selectedAddress.addressLine;
        }
        if (selectedAddress.area != null && selectedAddress.area!.isNotEmpty) {
          queryParams['area'] = selectedAddress.area;
        }
        if (selectedAddress.addressType.isNotEmpty) {
          queryParams['address_type'] = selectedAddress.addressType;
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

  Future<Response> getPushAds() async {
    final queryParams = _getLocationParams();
    queryParams['type'] = 'push';
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeAds, query: queryParams);
  }

  Future<Response> getAds() async {
    final queryParams = _getLocationParams();
    queryParams['type'] = 'carousel';
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeAds, query: queryParams);
  }

  Future<Response> getRibbonBanner() async {
    return await ref
        .read(apiClientProvider)
        .get(AppConstants.getHomeRibbonBanner);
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
