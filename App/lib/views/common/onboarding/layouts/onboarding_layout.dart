import 'dart:async';
import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/offline.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/models/eCommerce/onboarding/onboarding_page_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/onboarding/onboarding_service.dart';
import 'package:fishmongers/utils/api_client.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/notification_handler.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/image_cache_config.dart';

class OnboardingLayout extends ConsumerStatefulWidget {
  const OnboardingLayout({super.key});

  @override
  ConsumerState<OnboardingLayout> createState() => _OnboardingLayoutState();
}

class _OnboardingLayoutState extends ConsumerState<OnboardingLayout> {
  PageController pageController = PageController();
  List<OnboardingPageModel> onboardingPages = [];
  bool isLoading = true;
  Timer? _timer;
  bool _isDataInitialized = false;

  final Set<int> _loadedPages = {};

  @override
  void initState() {
    super.initState();
    pageController.addListener(() {
      int? newPage = pageController.page?.round();
      if (ref.read(currentPageController) != newPage && newPage != null) {
        // We handle state update in onPageChanged mostly, but safe to keep sync if needed
      }
    });

    // Unified initialization
    _init();
  }

  Future<void> _init() async {
    // 1. Initialize app data in parallel without blocking onboarding rendering
    _initializeApp();

    // 2. Load pages instantly (from local Hive cache if available)
    if (mounted) {
      await _loadOnboardingPages();
    }
  }

  Future<void> _initializeApp() async {
    // Check connectivity and load master data / auth token
    final isConnected = await ConnectivityWrapper.instance.isConnected;
    if (isConnected) {
      await _loadMasterDataAndAuth();
    }

    // Listen for connectivity changes if initial check failed or to keep synced
    ConnectivityWrapper.instance.onStatusChange.listen((event) {
      if (event == ConnectivityStatus.CONNECTED && !_isDataInitialized) {
        _loadMasterDataAndAuth();
      }
    });
  }

  Future<void> _loadMasterDataAndAuth() async {
    if (_isDataInitialized) return;

    debugPrint('📡 ONBOARDING: Loading master data and auth...');
    ref
        .read(masterControllerProvider.notifier)
        .getMasterData()
        .then((response) {
      if (response?.data.themeColors.primaryColor != null) {
        ref
            .read(hiveServiceProvider)
            .setPrimaryColor(color: response!.data.themeColors.primaryColor);
      }
      if (response?.data.appLogo != null) {
        ref.read(hiveServiceProvider).setAppLogo(logo: response!.data.appLogo);
      }
      if (response?.data.appName != null) {
        ref.read(hiveServiceProvider).setAppName(name: response!.data.appName);
      }
      if (response?.data.splashLogo != null) {
        ref
            .read(hiveServiceProvider)
            .setSplashLogo(splashLogo: response!.data.splashLogo);
      }
    });

    ref.read(hiveServiceProvider).loadTokenAndUser().then((data) {
      if (data != null) {
        final authToken = data[1];
        final user = data[2];

        if (authToken != null && user != null) {
          debugPrint('✅ ONBOARDING: User authenticated, updating token');
          ref.read(apiClientProvider).updateToken(token: authToken);
        }
      }
      _isDataInitialized = true;

      // Trigger early dashboard Phase 1 loading while user is viewing onboarding
      debugPrint('🚀 ONBOARDING: Triggering early dashboard Phase 1 load...');
      ref
          .read(dashboardControllerProvider.notifier)
          .loadDashboardProgressively();
    });
  }

  Future<void> _loadOnboardingPages() async {
    final pages =
        await ref.read(onboardingServiceProvider).getOnboardingPages();

    // Deduplicate pages based on ID/content (OnboardingPageModel has == operator)
    final uniquePages = pages.toSet().toList();

    debugPrint(
        'DEBUG: Loaded ${pages.length} pages, Unique: ${uniquePages.length}');

    // If no pages from backend, skip onboarding entirely
    if (uniquePages.isEmpty) {
      _finishOnboarding();
      return;
    }

    if (mounted) {
      setState(() {
        onboardingPages = uniquePages;
        isLoading = false;
      });
      // Do NOT start timer here immediately.
      // It will start when the first page's image notifies it's ready via frameBuilder.
    }
  }

  void _startTimer() {
    _timer?.cancel();
    // User requested exact 3 seconds from start of playback
    _timer = Timer(const Duration(seconds: 3), _handleAutoNavigation);
  }

  void _onPageImageReady(int index) {
    if (!_loadedPages.contains(index)) {
      _loadedPages.add(index);

      // If this page is currently visible, start the timer now
      // Use the provider as the source of truth for "current page index" in view
      final currentIndex = ref.read(currentPageController);
      if (index == currentIndex) {
        debugPrint(
            '🎬 ONBOARDING: Image ready for page $index, starting 3s timer');
        _startTimer();
      } else {
        debugPrint(
            'Cache ONBOARDING: Image ready for page $index (background)');
      }
    }
  }

  void _handleAutoNavigation() {
    if (!mounted) return;

    final int currentPage = pageController.page?.round() ?? 0;
    final int lastPageIndex = onboardingPages.length - 1;

    if (currentPage < lastPageIndex) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.linear,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    _timer?.cancel();
    ref.read(hiveServiceProvider).setFirstOpenValue(value: true);
    context.nav.pushNamedAndRemoveUntil(
      Routes.getCoreRouteName(AppConstants.appServiceName),
      (route) => false,
    );

    // Handle any pending notification after navigation is complete
    Future.delayed(const Duration(milliseconds: 800), () {
      handlePendingNotification();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      final bool isSystemDark =
          MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final Color bgColor = isSystemDark ? Colors.black : Colors.white;

      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Assets.png.splashLogo.image(width: 260.w, fit: BoxFit.contain),
        ),
      );
    }

    final lastPageIndex = onboardingPages.length - 1;

    // Show splash screen visual while loading or if no pages
    if (onboardingPages.isEmpty) {
      final bool isSystemDark =
          MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      final Color bgColor = isSystemDark ? Colors.black : Colors.white;

      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Assets.png.splashLogo.image(width: 260.w, fit: BoxFit.contain),
        ),
      );
    }

    return ConnectivityWidgetWrapper(
      offlineWidget: const OfflineScreen(),
      child: Scaffold(
        body: PageView.builder(
          controller: pageController,
          itemCount: onboardingPages.length,
          onPageChanged: (page) {
            ref.read(currentPageController.notifier).state = page;
            if (page == lastPageIndex && !ref.read(isOnboardingLastPage)) {
              ref.read(isOnboardingLastPage.notifier).state = true;
            } else if (ref.read(isOnboardingLastPage)) {
              ref.read(isOnboardingLastPage.notifier).state = false;
            }

            // Timer Logic for new page
            _timer?.cancel();
            if (_loadedPages.contains(page)) {
              debugPrint(
                  '🎬 ONBOARDING: Page $page changed & image already ready. Starting timer.');
              _startTimer();
            } else {
              debugPrint(
                  '⏳ ONBOARDING: Page $page changed, waiting for image...');
              // Timer will be started by _onPageImageReady when frame loads
            }
          },
          itemBuilder: (context, index) {
            final page = onboardingPages[index];
            final isAssetImage = page.imageUrl?.startsWith('assets/') ?? false;

            return Stack(
              children: [
                // Background Image
                isAssetImage
                    ? Image.asset(
                        page.imageUrl!,
                        height: MediaQuery.of(context).size.height,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        frameBuilder:
                            (context, child, frame, wasSynchronouslyLoaded) {
                          if (frame != null) {
                            WidgetsBinding.instance.addPostFrameCallback(
                                (_) => _onPageImageReady(index));
                          }
                          return child;
                        },
                      )
                    : (page.imageUrl != null && page.imageUrl!.isNotEmpty)
                        ? CachedNetworkImage(
                            imageUrl: page.imageUrl!,
                            cacheManager: CustomImageCacheManager(),
                            height: MediaQuery.of(context).size.height,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            imageBuilder: (context, imageProvider) {
                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => _onPageImageReady(index));
                              return Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              );
                            },
                            placeholder: (context, url) => Container(
                              color: colors(context)
                                  .primaryColor
                                  ?.withOpacity(0.1),
                            ),
                            errorWidget: (context, url, error) {
                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => _onPageImageReady(index));
                              return Container(
                                color: colors(context)
                                    .primaryColor
                                    ?.withOpacity(0.1),
                                child: const Center(
                                  child: Icon(Icons.image_not_supported,
                                      size: 50),
                                ),
                              );
                            },
                          )
                        : Container(
                            color:
                                colors(context).primaryColor?.withOpacity(0.1),
                          ),

                // Bottom Content
                if ((page.title != null && page.title!.isNotEmpty) ||
                    (page.description != null && page.description!.isNotEmpty))
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      top: false, // Only protect bottom
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.w, vertical: 20.h),
                        margin: EdgeInsets.only(top: 8.h),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24.sp)),
                            color: Colors.white.withValues(alpha: 0.8)),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                onboardingPages.length,
                                (dotIndex) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: ref.watch(currentPageController) ==
                                            dotIndex
                                        ? colors(context).primaryColor
                                        : EcommerceAppColor.white,
                                    borderRadius: BorderRadius.circular(30.sp),
                                  ),
                                  height: 8.h,
                                  width:
                                      ref.watch(currentPageController) == dotIndex
                                          ? 26
                                          : 8.w,
                                ),
                              ).toList(),
                            ),
                            if (page.title != null && page.title!.isNotEmpty) ...[
                              Gap(30.h),
                              Text(
                                page.title!,
                                textAlign: TextAlign.center,
                                style: AppTextStyle(context).title.copyWith(
                                    fontSize: 24.sp, fontWeight: FontWeight.bold),
                              ),
                            ],
                            if (page.description != null &&
                                page.description!.isNotEmpty) ...[
                              Gap(20.h),
                              Text(
                                page.description!,
                                style: AppTextStyle(context)
                                    .bodyTextSmall
                                    .copyWith(fontSize: 14.sp),
                                textAlign: TextAlign.center,
                              ),
                            ],
                            Gap(40.h),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
