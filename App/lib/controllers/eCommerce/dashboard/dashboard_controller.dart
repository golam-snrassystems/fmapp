import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart' as dash;
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story_section.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart' as cat;
import 'package:fishmongers/services/eCommerce/dashboard_service/dashboard_service.dart';
import 'package:fishmongers/utils/request_handler.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, AsyncValue<dash.Dashboard>>(
        (ref) {
  ref.keepAlive();
  final controller = DashboardController(ref);
  controller.loadDashboardSequentially(); // Load one by one
  return controller;
});

class DashboardController extends StateNotifier<AsyncValue<dash.Dashboard>> {
  final Ref ref;
  DashboardController(this.ref) : super(const AsyncLoading());

  /// Sequential loading - loads each API one after another
  Future<void> loadDashboardSequentially() async {
    try {
      // Auto-update device token
      ref.read(authServiceProvider).updateDeviceToken();

      final service = ref.read(dashboardServiceProvider);

      // Initialize with empty dashboard
      state = AsyncData(dash.Dashboard());

      // Load each endpoint sequentially to reduce server stress
      await _loadBanners(service);
      await _loadCategories(service);
      await _loadCitiesAndDelivery(service);
      await _loadAds(service);
      await _loadFlashSales(service);
      await _loadSpecialCategories(service);
      await _loadStorySections(service);

      debugPrint('✅ All dashboard data loaded sequentially');
    } catch (error, stackTrace) {
      debugPrint('❌ Dashboard loading error: $error');
      state = AsyncError<dash.Dashboard>(
        error is DioException ? ApiInterceptors.handleError(error) : error,
        stackTrace,
      );
    }
  }

  Future<void> _loadBanners(service) async {
    try {
      final response = await service.getBanners();
      final bannersData = response.data['data'];

      if (state.hasValue) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          banners: bannersData != null
              ? List<dash.Banner>.from(
                  (bannersData as List<dynamic>).map<dash.Banner>(
                    (x) => dash.Banner.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Banners loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Banners failed: $e');
    }
  }

  Future<void> _loadCategories(service) async {
    try {
      final response = await service.getCategories();
      final categoriesData = response.data['data'];

      if (state.hasValue) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          categories: categoriesData != null
              ? List<cat.Category>.from(
                  (categoriesData as List<dynamic>).map<cat.Category>(
                    (x) => cat.Category.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Categories loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Categories failed: $e');
    }
  }

  Future<void> _loadCitiesAndDelivery(service) async {
    try {
      final response = await service.getDashboardData();
      final dashboardData = response.data['data'];

      if (state.hasValue && dashboardData != null) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          cities: dashboardData['cities'] != null
              ? List<dash.CityStatus>.from(
                  (dashboardData['cities'] as List<dynamic>)
                      .map<dash.CityStatus>(
                    (x) => dash.CityStatus.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
          currentCity: dashboardData['current_city'] as String?,
          minDeliveryMinutes: dashboardData['min_delivery_minutes'] != null
              ? (dashboardData['min_delivery_minutes'] as num).toInt()
              : null,
          deliveryWindow: dashboardData['delivery_window'] != null
              ? dash.DeliveryWindow.fromMap(dashboardData['delivery_window'])
              : null,
        ));
        debugPrint('✅ Cities & delivery loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Cities & delivery failed: $e');
    }
  }

  Future<void> _loadAds(service) async {
    try {
      final response = await service.getAds();
      final adsData = response.data['data'];

      if (state.hasValue) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          ads: adsData != null
              ? List<FeaturedAd>.from(
                  (adsData as List<dynamic>).map<FeaturedAd>(
                    (x) => FeaturedAd.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Ads loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Ads failed: $e');
    }
  }

  Future<void> _loadFlashSales(service) async {
    try {
      final response = await service.getFlashSales();
      final flashSalesData = response.data['data'];

      debugPrint('🔍 Flash sales raw response: $flashSalesData');

      if (state.hasValue && flashSalesData != null) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          runningFlashSale: flashSalesData['running_flash_sale'] != null
              ? List<RunningFlashSale>.from(
                  (flashSalesData['running_flash_sale'] as List<dynamic>)
                      .map<RunningFlashSale>(
                    (x) => RunningFlashSale.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Flash sales loaded');
      }
    } catch (e, stack) {
      debugPrint('⚠️ Flash sales failed: $e');
      debugPrint('Stack: $stack');
    }
  }

  Future<void> _loadSpecialCategories(service) async {
    try {
      final response = await service.getSpecialCategories();
      final specialCategoriesData = response.data['data'];

      if (state.hasValue) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          specialCategories: specialCategoriesData != null
              ? List<SpecialCategory>.from(
                  (specialCategoriesData as List<dynamic>).map<SpecialCategory>(
                    (x) => SpecialCategory.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Special categories loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Special categories failed: $e');
    }
  }

  Future<void> _loadStorySections(service) async {
    try {
      final response = await service.getStorySections();
      final storySectionsData = response.data['data'];

      if (state.hasValue) {
        final current = state.value!;
        state = AsyncData(current.copyWith(
          storySections: storySectionsData != null
              ? List<StorySection>.from(
                  (storySectionsData as List<dynamic>).map<StorySection>(
                    (x) => StorySection.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null,
        ));
        debugPrint('✅ Story sections loaded');
      }
    } catch (e) {
      debugPrint('⚠️ Story sections failed: $e');
    }
  }

  /// Manual refresh
  Future<void> refreshDashboard({bool keepPreviousData = false}) async {
    if (keepPreviousData && state.hasValue) {
      state = AsyncLoading<dash.Dashboard>().copyWithPrevious(state);
    } else {
      state = const AsyncLoading();
    }

    await loadDashboardSequentially();
  }
}
