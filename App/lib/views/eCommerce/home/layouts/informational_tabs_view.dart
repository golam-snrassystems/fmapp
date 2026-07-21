import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_text_style.dart';

class DoubtFreeInfoView extends StatelessWidget {
  const DoubtFreeInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doubt Free'),
        backgroundColor: colors(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Hero Image
            _buildHeroSection(),
            
            // Benefits Grid
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Why Choose FishMongers?',
                    style: AppTextStyle(context).title.copyWith(fontSize: 24.sp),
                  ),
                  Gap(16.h),
                  _buildBenefitItem(
                    context,
                    icon: Icons.verified_user_outlined,
                    title: '100% Quality Assurance',
                    description: 'Every product undergoes 15+ quality checks before reaching your doorstep.',
                  ),
                  _buildBenefitItem(
                    context,
                    icon: Icons.timer_outlined,
                    title: 'Express Delivery',
                    description: 'Get your orders delivered within 45-90 minutes, guaranteed fresh.',
                  ),
                  _buildBenefitItem(
                    context,
                    icon: Icons.science_outlined,
                    title: 'Chemical Free',
                    description: 'No added preservatives or chemicals. Pure, natural taste as intended.',
                  ),
                  _buildBenefitItem(
                    context,
                    icon: Icons.eco_outlined,
                    title: 'Sustainably Sourced',
                    description: 'We partner directly with farmers and fishermen who follow sustainable practices.',
                  ),
                ],
              ),
            ),
            
            // Quality Process Section
            _buildProcessSection(context),
            
            Gap(40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      height: 250.h,
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FA),
      ),
      child: Stack(
        children: [
          // This should be a high-quality asset from the content team
          // Using a placeholder style for now
          const Center(
            child: Icon(Icons.verified_outlined, size: 100, color: Colors.green),
          ),
          Positioned(
            bottom: 20.h,
            left: 20.w,
            right: 20.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'DOUBT FREE',
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Colors.green.shade700,
                  ),
                ),
                Text(
                  'Transparency you can taste.',
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(BuildContext context, {
    required IconData icon,
    required String title,
    required String description
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: colors(context).primaryColor!.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: colors(context).primaryColor, size: 28.sp),
          ),
          Gap(16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle(context).subTitle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                  ),
                ),
                Gap(4.h),
                Text(
                  description,
                  style: AppTextStyle(context).bodyText.copyWith(
                    color: Colors.grey.shade600,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      color: Colors.grey.shade100,
      child: Column(
        children: [
          Text(
            'Our Process',
            style: AppTextStyle(context).title.copyWith(fontSize: 22.sp),
          ),
          Gap(24.h),
          _buildProcessStep('1', 'Sourcing', 'Hand-picked from the best sources.'),
          _buildProcessStep('2', 'Cleaning', 'Thoroughly cleaned with ozonated water.'),
          _buildProcessStep('3', 'Packing', 'Vacuum packed to maintain deep-chill.'),
          _buildProcessStep('4', 'Delivery', 'Temperature controlled last-mile delivery.'),
        ],
      ),
    );
  }

  Widget _buildProcessStep(String number, String title, String description) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15.r,
            backgroundColor: Colors.green,
            child: Text(number, style: const TextStyle(color: Colors.white)),
          ),
          Gap(16.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(description, style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp)),
            ],
          ),
        ],
      ),
    );
  }
}
