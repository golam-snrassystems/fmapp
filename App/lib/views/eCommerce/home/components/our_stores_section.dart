import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class OurStoresSection extends ConsumerWidget {
  final Color? backgroundColor;
  const OurStoresSection({super.key, this.backgroundColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardControllerProvider);

    return dashboardState.when(
      data: (dashboard) {
        if (dashboard.cities == null || dashboard.cities!.isEmpty) {
          return const SizedBox.shrink();
        }

        final adaptiveTextColor = GlobalFunction.getAdaptiveTextColor(
            backgroundColor: backgroundColor, context: context);

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.transparent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  'Our Stores',
                  style: AppTextStyle(context).subTitle.copyWith(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: adaptiveTextColor,
                      ),
                ),
              ),
              Gap(16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 4.w,
                  runSpacing: 20.h,
                  children: dashboard.cities!.map((city) {
                    final double itemWidth = (MediaQuery.of(context).size.width - 32.w - (4.w * 2)) / 3.1; // Slightly less than 3 to ensure 3 fit
                    return SizedBox(
                      width: itemWidth,
                      child: GestureDetector(
                        onTap: () {
                          // Clear previous shops to prevent flicker
                          ref
                              .read(shopControllerProvider.notifier)
                              .clearShops();

                          // Pass city name as argument to ShopsView
                          context.nav.pushNamed(
                            Routes.getShopsViewRouteName(
                                AppConstants.appServiceName),
                            arguments: city.name,
                          );
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 75.w,
                              height: 75.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.grey[200],
                                border: Border.all(
                                  color: Colors.orange.withOpacity(0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: city.image != null
                                  ? ClipOval(
                                      child: CachedNetworkImage(
                                        imageUrl: city.image!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Center(
                                          child: SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child:
                                                const CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (context, url, error) =>
                                            Icon(Icons.location_city,
                                                color: Colors.grey, size: 30.sp),
                                      ),
                                    )
                                  : Icon(Icons.location_city,
                                      color: Colors.grey, size: 30.sp),
                            ),
                            Gap(8.h),
                            Text(
                              city.name,
                              style: AppTextStyle(context).bodyText.copyWith(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                    color: adaptiveTextColor,
                                  ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
      error: (_, __) => const SizedBox.shrink(),
      loading: () => const SizedBox.shrink(),
    );
  }
}
