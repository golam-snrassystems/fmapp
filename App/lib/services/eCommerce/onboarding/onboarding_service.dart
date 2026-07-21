import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/onboarding/onboarding_page_model.dart';
import 'package:fishmongers/utils/api_client.dart';

class OnboardingService {
  final Ref ref;
  OnboardingService(this.ref);

  Future<List<OnboardingPageModel>> getOnboardingPages() async {
    final box = Hive.box(AppConstants.appSettingsBox);

    // 1. Load from cache instantly if available
    List<OnboardingPageModel> cachedPages = [];
    try {
      final cachedData = box.get('onboarding_pages_cache');
      if (cachedData != null) {
        final List<dynamic> pagesList = cachedData;
        cachedPages = pagesList
            .map((page) => OnboardingPageModel.fromMap(
                Map<String, dynamic>.from(page)))
            .toList();
      }
    } catch (e) {
      debugPrint('Error reading onboarding cache: $e');
    }

    // 2. Fetch from API in background (or await if no cache)
    if (cachedPages.isNotEmpty) {
      // Fire and forget API fetch to update cache for next time
      Future.microtask(() async {
        try {
          final response = await ref.read(apiClientProvider).get(
              'https://staging-retail.fishmongers.biz/api/v1/onboarding-pages');
          if (response.statusCode == 200) {
            final List<dynamic> pages = response.data['data']['pages'] ?? [];
            await box.put('onboarding_pages_cache', pages);
          }
        } catch (_) {}
      });
      return cachedPages;
    } else {
      // No cache available (first launch), fetch from API directly
      try {
        final response = await ref.read(apiClientProvider).get(
            'https://staging-retail.fishmongers.biz/api/v1/onboarding-pages');

        if (response.statusCode == 200) {
          final List<dynamic> pages = response.data['data']['pages'] ?? [];
          await box.put('onboarding_pages_cache', pages);
          return pages
              .map((page) => OnboardingPageModel.fromMap(page))
              .toList();
        }
        return [];
      } catch (e) {
        return [];
      }
    }
  }
}

final onboardingServiceProvider = Provider((ref) => OnboardingService(ref));

// Provider to fetch and cache onboarding pages
final onboardingPagesProvider =
    FutureProvider<List<OnboardingPageModel>>((ref) async {
  return ref.read(onboardingServiceProvider).getOnboardingPages();
});
