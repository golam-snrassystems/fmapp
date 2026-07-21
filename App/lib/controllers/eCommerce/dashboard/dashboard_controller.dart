import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard.dart' as dash;
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/models/eCommerce/ribbon_banner/ribbon_banner.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story_section.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart' as cat;
import 'package:fishmongers/services/eCommerce/dashboard_service/dashboard_service.dart';
import 'package:fishmongers/utils/request_handler.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/models/eCommerce/ad/bottom_modal_ad.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard_section.dart';
import 'package:fishmongers/services/eCommerce/auth_service/auth_service.dart';
import 'package:geocoding/geocoding.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/services/common/video_cache_service.dart';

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

  /// Flag to track if we are in a fresh load cycle (e.g. after location change)
  /// If true, we allow "disabled" recipe settings to overwrite "enabled" ones
  /// because we assume the new city's data is the source of truth.
  bool _isFreshLoadCycle = false;

  /// Optimized dashboard loading - consolidation of multiple requests into one /home call
  Future<void> loadDashboardProgressively({bool force = false}) async {
    // Prevent redundant calls if data is already being fetched or exists
    if (!force &&
        state.hasValue &&
        (state.value?.banners?.isNotEmpty ?? false)) {
      debugPrint('ℹ️ Dashboard already has data, skipping load');
      return;
    }

    // If forced (e.g. location change), mark as fresh cycle to allow settings reset
    if (force) {
      _isFreshLoadCycle = true;
    }

    try {
      // Auto-update device token
      ref.read(authServiceProvider).updateDeviceToken();

      final service = ref.read(dashboardServiceProvider);

      // Prepare initial state if absolutely empty
      if (!state.hasValue) {
        state = AsyncData(dash.Dashboard());
      }

      debugPrint('🚀 Loading consolidated dashboard data...');
      final response = await service.getDashboardData();
      final data = response.data['data'];

      if (data != null) {
        _updateData((current) => current.copyWith(
              banners: data['banners'] != null
                  ? List<dash.Banner>.from(
                      (data['banners'] as List<dynamic>).map<dash.Banner>(
                        (x) => dash.Banner.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.banners,
              categories: data['categories'] != null
                  ? List<cat.Category>.from(
                      (data['categories'] as List<dynamic>).map<cat.Category>(
                        (x) => cat.Category.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.categories,
              cities: data['cities'] != null
                  ? List<dash.CityStatus>.from(
                      (data['cities'] as List<dynamic>).map<dash.CityStatus>(
                        (x) =>
                            dash.CityStatus.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.cities,
              informationalTabs: data['informational_tabs'] != null
                  ? List<dash.InformationalTab>.from(
                      (data['informational_tabs'] as List<dynamic>)
                          .map<dash.InformationalTab>(
                        (x) => dash.InformationalTab.fromJson(
                            x as Map<String, dynamic>),
                      ),
                    )
                  : current.informationalTabs,
              recipeSettings:
                  _parseRecipeSettings(data) ?? current.recipeSettings,
              ads: data['ads'] != null
                  ? List<FeaturedAd>.from(
                      (data['ads'] as List<dynamic>)
                          .map<FeaturedAd>(
                            (x) =>
                                FeaturedAd.fromMap(x as Map<String, dynamic>),
                          )
                          .where((ad) => !ad.useAsPush),
                    )
                  : current.ads,
              pushAds: data['push_ads'] != null
                  ? List<FeaturedAd>.from(
                      (data['push_ads'] as List<dynamic>)
                          .map<FeaturedAd>(
                            (x) =>
                                FeaturedAd.fromMap(x as Map<String, dynamic>),
                          )
                          .where((ad) => ad.useAsPush),
                    )
                  : (data['ads'] != null
                      ? List<FeaturedAd>.from(
                          (data['ads'] as List<dynamic>)
                              .map<FeaturedAd>(
                                (x) => FeaturedAd.fromMap(
                                    x as Map<String, dynamic>),
                              )
                              .where((ad) => ad.useAsPush),
                        )
                      : current.pushAds),
              ribbonBanners: data['ribbon_banner'] != null
                  ? [
                      RibbonBanner.fromMap(
                          data['ribbon_banner'] as Map<String, dynamic>)
                    ]
                  : current.ribbonBanners,
              runningFlashSale: data['running_flash_sale'] != null
                  ? List<RunningFlashSale>.from(
                      (data['running_flash_sale'] as List<dynamic>)
                          .map<RunningFlashSale>(
                        (x) =>
                            RunningFlashSale.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.runningFlashSale,
              specialCategories: data['special_categories'] != null
                  ? List<SpecialCategory>.from(
                      (data['special_categories'] as List<dynamic>)
                          .map<SpecialCategory>(
                        (x) =>
                            SpecialCategory.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.specialCategories,
              storySections: data['story_sections'] != null
                  ? List<StorySection>.from(
                      (data['story_sections'] as List<dynamic>)
                          .map<StorySection>(
                        (x) => StorySection.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.storySections,
              homePageSettings:
                  data['home_page_settings'] as Map<String, dynamic>? ??
                      current.homePageSettings,
              layout: data['layout'] != null
                  ? List<DashboardSection>.from(
                      (data['layout'] as List<dynamic>).map<DashboardSection>(
                        (x) =>
                            DashboardSection.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.layout,
              scrollingSections: data['scrolling_sections'] != null
                  ? List<dash.ScrollingSection>.from(
                      (data['scrolling_sections'] as List<dynamic>)
                          .map<dash.ScrollingSection>(
                        (x) => dash.ScrollingSection.fromMap(
                            x as Map<String, dynamic>),
                      ),
                    )
                  : current.scrollingSections,
              bottomModalAds: data['bottom_modal_ads'] != null
                  ? List<BottomModalAd>.from(
                      (data['bottom_modal_ads'] as List<dynamic>)
                          .map<BottomModalAd>(
                        (x) => BottomModalAd.fromMap(x as Map<String, dynamic>),
                      ),
                    )
                  : current.bottomModalAds,
              priceCategories: data['price_categories'] != null
                  ? List<dash.PriceCategory>.from(
                      (data['price_categories'] as List<dynamic>)
                          .map<dash.PriceCategory>(
                        (x) => dash.PriceCategory.fromMap(
                            x as Map<String, dynamic>),
                      ),
                    )
                  : current.priceCategories,
            ));

        if (data['price_categories'] != null) {
          debugPrint(
              '🏷️ Parsed ${(data['price_categories'] as List).length} price categories');
        }

        debugPrint('✅ Dashboard consolidated data loaded successfully');

        // Pre-cache ads after main data is loaded to avoid blocking
        _precacheMedia(data['ads'] ?? []);
        _precacheBottomModalAds(data['bottom_modal_ads'] ?? []);
      }
    } catch (error, stackTrace) {
      debugPrint('❌ Dashboard loading error: $error');
      state = AsyncError<dash.Dashboard>(
        error is DioException ? ApiInterceptors.handleError(error) : error,
        stackTrace,
      );
    }
  }

  void _precacheMedia(dynamic adsData) {
    if (adsData is! List) return;
    try {
      for (var adRaw in adsData) {
        final ad = FeaturedAd.fromMap(adRaw as Map<String, dynamic>);
        if (ad.mediaType != 'video' && ad.mediaUrl.isNotEmpty) {
          precacheImage(
              CachedNetworkImageProvider(
                ad.mediaUrl,
                maxWidth: 1920,
                maxHeight: 1920,
              ),
              GlobalFunction.navigatorKey.currentContext!);
        } else if (ad.mediaType == 'video' && ad.mediaUrl.isNotEmpty) {
          // Pre-cache video in the background non-blockingly
          Future.microtask(() {
            ref.read(videoCacheServiceProvider).preCacheVideo(ad.mediaUrl);
          });
        }
      }
    } catch (e) {
      debugPrint('⚠️ Pre-cache failed: $e');
    }
  }

  void _precacheBottomModalAds(dynamic adsData) {
    if (adsData is! List) return;
    try {
      for (var adRaw in adsData) {
        final ad = BottomModalAd.fromMap(adRaw as Map<String, dynamic>);
        // Pre-cache both thumbnail and modal image
        for (var url in [ad.thumbnailUrl, ad.modalImageUrl]) {
          if (url.isNotEmpty) {
            precacheImage(
                CachedNetworkImageProvider(
                  url,
                  maxWidth: 1920,
                  maxHeight: 1920,
                ),
                GlobalFunction.navigatorKey.currentContext!);
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Bottom Modal Ad pre-cache failed: $e');
    }
  }

  /// Atomically update state by reading the latest value
  void _updateData(dash.Dashboard Function(dash.Dashboard) updater) {
    if (state.hasValue) {
      state = AsyncData(updater(state.value!));
    }
  }

  /// Centralized recipe settings parsing with priority logic
  dash.RecipeSettings? _parseRecipeSettings(dynamic data) {
    if (data == null || data is! Map || data['recipe_settings'] == null) {
      return null;
    }

    try {
      final settings = dash.RecipeSettings.fromMap(
          data['recipe_settings'] as Map<String, dynamic>);

      // CRITICAL: Fresh load cycle logic
      // If this is the FIRST time we're receiving recipe settings in a NEW cycle (e.g. city change),
      // we MUST accept them regardless of whether they are enabled OR disabled.
      // This allows resetting the recipe state for a new city.
      if (_isFreshLoadCycle) {
        debugPrint(
            '🔄 Fresh load cycle: Overriding recipe settings (enabled: ${settings.isEnabled})');
        _isFreshLoadCycle =
            false; // Reset the flag once we consume first settings
        return settings;
      }

      // Only return if it's explicitly enabled or if we have no existing settings
      // This prevents "disabled" placeholders from random APIs overwriting the real settings
      if (settings.isEnabled || state.value?.recipeSettings == null) {
        return settings;
      }

      // If disabled but existing settings are enabled, keep the enabled ones
      if (state.value?.recipeSettings?.isEnabled == true) {
        return state.value!.recipeSettings;
      }

      return settings;
    } catch (e) {
      debugPrint('⚠️ Error parsing recipe settings: $e');
      return null;
    }
  }

  /// Manual refresh
  Future<void> refreshDashboard({bool keepPreviousData = false}) async {
    if (keepPreviousData && state.hasValue) {
      state = AsyncLoading<dash.Dashboard>().copyWithPrevious(state);
    } else {
      state = const AsyncLoading();
    }

    await loadDashboardProgressively(force: true);
  }

  /// Optimistically update the current city from the given address coordinates
  /// This eliminates the delay while waiting for the full dashboard API response.
  Future<void> updateAddressImmediately(AddAddress address) async {
    // If we have an area or city, use it immediately
    if (address.area != null && address.area!.isNotEmpty) {
      debugPrint('📍 Optimistically updating city to: ${address.area}');
      _updateData((current) => current.copyWith(currentCity: address.area));
      return;
    }

    // Otherwise, try a fast local reverse-geocode
    if (address.latitude != null && address.longitude != null) {
      try {
        final lat = double.tryParse(address.latitude!);
        final lng = double.tryParse(address.longitude!);

        if (lat != null && lng != null) {
          debugPrint('📍 Fetching local city name via geocoding...');
          final placemarks = await placemarkFromCoordinates(lat, lng);
          if (placemarks.isNotEmpty) {
            final place = placemarks[0];
            final cityName = place.locality ?? place.subLocality ?? '';
            if (cityName.isNotEmpty) {
              debugPrint('✅ Optimistically updating city to: $cityName');
              _updateData((current) => current.copyWith(currentCity: cityName));
            }
          }
        }
      } catch (e) {
        debugPrint('⚠️ Local geocoding failed: $e');
      }
    }
  }
}
