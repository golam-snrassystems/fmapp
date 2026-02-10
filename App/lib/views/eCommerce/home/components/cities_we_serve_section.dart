import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/dashboard/dashboard_controller.dart';

class CitiesWeServeSection extends ConsumerWidget {
  const CitiesWeServeSection({super.key});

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
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cities We Serve',
                style: AppTextStyle(context).title.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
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
