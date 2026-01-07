import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/gen/assets.gen.dart';
import 'package:fishmongers/models/eCommerce/onboarding/onboarding_page_model.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/onboarding/onboarding_service.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';

class OnboardingLayout extends ConsumerStatefulWidget {
  const OnboardingLayout({super.key});

  @override
  ConsumerState<OnboardingLayout> createState() => _OnboardingLayoutState();
}

class _OnboardingLayoutState extends ConsumerState<OnboardingLayout> {
  PageController pageController = PageController();
  List<OnboardingPageModel> onboardingPages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    pageController.addListener(() {
      int? newPage = pageController.page?.round();
      if (newPage != ref.read(currentPageController)) {
        setState(() {
          ref.read(currentPageController.notifier).state = newPage!;
        });
      }
    });
    _loadOnboardingPages();
  }

  Future<void> _loadOnboardingPages() async {
    final pages = await ref.read(onboardingServiceProvider).getOnboardingPages();
    
    print('DEBUG: Loaded ${pages.length} onboarding pages');
    
    // If no pages from backend, skip onboarding entirely
    if (pages.isEmpty) {
      ref.read(hiveServiceProvider).setFirstOpenValue(value: true);
      if (mounted) {
        context.nav.pushNamedAndRemoveUntil(
          Routes.getCoreRouteName(AppConstants.appServiceName),
          (route) => false,
        );
      }
      return;
    }
    
    setState(() {
      onboardingPages = pages;
      isLoading = false;
    });
  }



  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final lastPageIndex = onboardingPages.length - 1;

    return Scaffold(
      body: PageView.builder(
        controller: pageController,
        itemCount: onboardingPages.length,
        onPageChanged: (page) {
          if (page == lastPageIndex && !ref.read(isOnboardingLastPage)) {
            ref.read(isOnboardingLastPage.notifier).state = true;
          } else if (ref.read(isOnboardingLastPage)) {
            ref.read(isOnboardingLastPage.notifier).state = false;
          }
        },
        itemBuilder: (context, index) {
          final page = onboardingPages[index];
          final isAssetImage = page.imageUrl?.startsWith('assets/') ?? false;
          
          return Stack(
            children: [
              isAssetImage
                  ? Image.asset(
                      page.imageUrl!,
                      height: MediaQuery.of(context).size.height,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : (page.imageUrl != null && page.imageUrl!.isNotEmpty)
                      ? Image.network(
                          page.imageUrl!,
                          height: MediaQuery.of(context).size.height,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: colors(context).primaryColor?.withOpacity(0.1),
                              child: const Center(
                                child: Icon(Icons.image_not_supported, size: 50),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: colors(context).primaryColor?.withOpacity(0.1),
                        ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  margin: EdgeInsets.only(top: 8.h),
                  decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24.sp)),
                      color: Colors.white.withValues(alpha: 0.8)),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          onboardingPages.length,
                          (dotIndex) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: ref
                                          .read(currentPageController.notifier)
                                          .state ==
                                      dotIndex
                                  ? colors(context).primaryColor
                                  : EcommerceAppColor.white,
                              borderRadius: BorderRadius.circular(30.sp),
                            ),
                            height: 8.h,
                            width: ref
                                        .read(currentPageController.notifier)
                                        .state ==
                                    dotIndex
                                ? 26
                                : 8.w,
                          ),
                        ).toList(),
                      ),
                      Gap(30.h),
                      Text(
                        page.title,
                        textAlign: TextAlign.center,
                        style: AppTextStyle(context).title.copyWith(
                            fontSize: 24.sp, fontWeight: FontWeight.bold),
                      ),
                      Gap(20.h),
                      Text(
                        page.description,
                        style: AppTextStyle(context)
                            .bodyTextSmall
                            .copyWith(fontSize: 14.sp),
                        textAlign: TextAlign.center,
                      ),
                      Gap(40.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              buttonText: 'Skip',
                              buttonColor: EcommerceAppColor.white,
                              buttonTextColor: EcommerceAppColor.black,
                              onPressed: () {
                                ref
                                    .read(hiveServiceProvider)
                                    .setFirstOpenValue(value: true);
                                context.nav.pushNamedAndRemoveUntil(
                                    Routes.getCoreRouteName(
                                        AppConstants.appServiceName),
                                    (route) => false);
                              },
                            ),
                          ),
                          Gap(20.w),
                          Expanded(
                            child: CustomButton(
                              buttonText: 'Next',
                              buttonColor: colors(context).primaryColor,
                              onPressed: () {
                                if (index < lastPageIndex) {
                                  pageController.nextPage(
                                      duration:
                                          const Duration(milliseconds: 300),
                                      curve: Curves.linear);
                                } else {
                                  ref
                                      .read(hiveServiceProvider)
                                      .setFirstOpenValue(value: true);
                                  context.nav.pushNamedAndRemoveUntil(
                                      Routes.getCoreRouteName(
                                          AppConstants.appServiceName),
                                      (route) => false);
                                }
                              },
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
