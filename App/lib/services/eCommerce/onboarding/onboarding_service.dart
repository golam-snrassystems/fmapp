import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/onboarding/onboarding_page_model.dart';
import 'package:fishmongers/utils/api_client.dart';

class OnboardingService {
  final Ref ref;
  OnboardingService(this.ref);

  Future<List<OnboardingPageModel>> getOnboardingPages() async {
    try {
      final response =
          await ref.read(apiClientProvider).get('https://staging-retail.fishmongers.biz/api/v1/onboarding-pages');
      
      if (response.statusCode == 200) {
        final List<dynamic> pages = response.data['data']['pages'] ?? [];
        return pages
            .map((page) => OnboardingPageModel.fromMap(page))
            .toList();
      }
      return [];
    } catch (e) {
      // Return empty list on error (app will use fallback)
      return [];
    }
  }
}

final onboardingServiceProvider = Provider((ref) => OnboardingService(ref));

// Provider to fetch and cache onboarding pages
final onboardingPagesProvider = FutureProvider<List<OnboardingPageModel>>((ref) async {
  return ref.read(onboardingServiceProvider).getOnboardingPages();
});
