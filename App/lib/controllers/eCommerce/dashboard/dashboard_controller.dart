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
  // Don't load immediately - let dashboard_layout trigger it after address is initialized
  return controller;
});

class DashboardController extends StateNotifier<AsyncValue<dash.Dashboard>> {
  final Ref ref;
  DashboardController(this.ref) : super(const AsyncLoading());

  /// Hybrid progressive loading - loads critical content first in parallel,
  /// then secondary content in parallel. Each API failure is isolated.
  Future<void> loadDashboardProgressively() async {
    try {
      // Auto-update device token
      ref.read(authServiceProvider).updateDeviceToken();

      final service = ref.read(dashboardServiceProvider);

      // Initialize with empty dashboard
      state = AsyncData(dash.Dashboard());

      // PHASE 1: Load critical above-the-fold content in parallel (fastest UX)
      debugPrint('🚀 Phase 1: Loading critical content in parallel...');
      await Future.wait([
        _loadBanners(service),
        _loadCategories(service),
        _loadCitiesAndDelivery(service),
      ]);
      debugPrint('✅ Phase 1 complete: Critical content loaded');

      // PHASE 2: Load secondary content in parallel (after critical content is visible)
      debugPrint('🚀 Phase 2: Loading secondary content in parallel...');
      await Future.wait([
        _loadAds(service),
        _loadFlashSales(service),
        _loadSpecialCategories(service),
        _loadStorySections(service),
      ]);
      debugPrint('✅ Phase 2 complete: All dashboard data loaded');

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
      final responseData = response.data['data'];

      if (state.hasValue && responseData != null) {
        final current = state.value!;

        List<FeaturedAd>? carouselAds;
        List<FeaturedAd>? pushAds;

        // Handle both old format (flat array) and new format (nested object)
        if (responseData is List) {
          // Old format: flat array - filter by use_as_push flag
          final allAds = responseData
              .map((x) => FeaturedAd.fromMap(x as Map<String, dynamic>))
              .toList();
          carouselAds = allAds.where((ad) => !ad.useAsPush).toList();
          pushAds = allAds.where((ad) => ad.useAsPush).toList();
        } else if (responseData is Map) {
          // New format: nested object with 'ads' and 'push_ads' keys
          final adsData = responseData['ads'];
          final pushAdsData = responseData['push_ads'];

          carouselAds = adsData != null
              ? List<FeaturedAd>.from(
                  (adsData as List<dynamic>).map<FeaturedAd>(
                    (x) => FeaturedAd.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null;
          pushAds = pushAdsData != null
              ? List<FeaturedAd>.from(
                  (pushAdsData as List<dynamic>).map<FeaturedAd>(
                    (x) => FeaturedAd.fromMap(x as Map<String, dynamic>),
                  ),
                )
              : null;
        }

        state = AsyncData(current.copyWith(
          ads: carouselAds,
          pushAds: pushAds,
        ));
        debugPrint(
            '✅ Ads loaded (carousel: ${carouselAds?.length ?? 0}, push: ${pushAds?.length ?? 0})');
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

    await loadDashboardProgressively();
  }
}
