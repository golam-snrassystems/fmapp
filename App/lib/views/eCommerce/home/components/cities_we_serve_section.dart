import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';

class CitiesWeServeSection extends StatelessWidget {
  const CitiesWeServeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cities = ['Bengaluru', 'Pune', 'Hyderabad', 'Kolkata', 'Agartala'];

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
            children: cities.map((city) {
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 6.h,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(
                    color: Colors.blue,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  city,
                  style: AppTextStyle(context).bodyText.copyWith(
                        color: Colors.blue,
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
  }
}
