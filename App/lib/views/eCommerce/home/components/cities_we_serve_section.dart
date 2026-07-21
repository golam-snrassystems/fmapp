import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';

class CitiesWeServeSection extends ConsumerWidget {
  final Color? backgroundColor;
  const CitiesWeServeSection({super.key, this.backgroundColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardControllerProvider);

    return dashboardState.when(
      data: (dashboard) {
        if (dashboard.cities == null || dashboard.cities!.isEmpty) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h).copyWith(top: 26.h), // 16 + 10 gap
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.transparent,
            border: Border.all(
              color: backgroundColor ?? Colors.transparent,
              width: 0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cities We Serve',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                      color: GlobalFunction.getAdaptiveTextColor(
                          backgroundColor: backgroundColor, context: context),
                    ),
              ),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 12.w,
                runSpacing: 12.h,
                children: dashboard.cities!.map((cityStatus) {
                  final baseColor = Colors.blue;

                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: baseColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(30.r),
                      border: Border.all(
                        color: baseColor,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      cityStatus.name,
                      style: AppTextStyle(context).bodyText.copyWith(
                            color: baseColor,
                            fontWeight: FontWeight.w500,
                            fontSize: 14.sp,
                          ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
      error: (_, __) => const SizedBox.shrink(),
      loading: () =>
          const SizedBox.shrink(), // Or show a shimmer info if preferred
    );
  }
}
