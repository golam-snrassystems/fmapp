import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:carousel_slider/carousel_slider.dart'; // Added
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/controllers/eCommerce/blog/blog_controller.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';
// Added for colors

class BlogsSection extends ConsumerWidget {
  final Color? backgroundColor;
  const BlogsSection({super.key, this.backgroundColor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🏗️ BlogsSection: Building widget...');

    try {
      bool isDark = isDarkMode();
      final blogsAsync = ref.watch(blogControllerProvider);
      debugPrint(
          '📊 BlogsSection: blogsAsync state: ${blogsAsync.runtimeType}');

      return blogsAsync.when(
        data: (blogs) {
          try {
            debugPrint('✅ BlogsSection: Got ${blogs.length} blogs');
            if (blogs.isEmpty) {
              debugPrint('ℹ️ BlogsSection: No blogs to display');
              return const SizedBox.shrink();
            }

            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: backgroundColor ?? Colors.transparent,
                border: Border.all(
                  color: backgroundColor ?? Colors.transparent,
                  width: 0,
                ),
              ),
              padding: EdgeInsets.only(top: 34.h, bottom: 16.h), // 24 + 10 gap
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Text(
                      'Freshness Stories',
                      style: AppTextStyle(context).title.copyWith(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w700,
                            color: GlobalFunction.getAdaptiveTextColor(
                                backgroundColor: backgroundColor,
                                context: context),
                          ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  CarouselSlider.builder(
                    itemCount: blogs.length,
                    itemBuilder: (context, index, realIndex) {
                      final blog = blogs[index];
                      return _buildBlogCard(
                        context,
                        blog.title,
                        blog.description,
                        blog.imageUrl ?? '',
                        blog.externalUrl,
                        isDark,
                      );
                    },
                    options: CarouselOptions(
                      aspectRatio: 2.0,
                      // height: 280.h,
                      viewportFraction: 0.9, // Wider than banners (0.8)
                      enableInfiniteScroll: true,
                      autoPlay: true,
                      autoPlayInterval: const Duration(seconds: 4),
                      enlargeCenterPage: true,
                      enlargeFactor: 0.2, // Subtle zoom effect
                    ),
                  ),
                ],
              ),
            );
          } catch (e, stack) {
            debugPrint('❌ BlogsSection: Error in data handler: $e');
            debugPrint('❌ Stack: $stack');
            return const SizedBox.shrink();
          }
        },
        loading: () {
          debugPrint('⏳ BlogsSection: Loading...');
          return const SizedBox.shrink();
        },
        error: (error, stack) {
          debugPrint('❌ BlogsSection: Error state: $error');
          debugPrint('❌ Stack trace: $stack');
          return const SizedBox.shrink();
        },
      );
    } catch (e, stack) {
      debugPrint('❌ BlogsSection: Fatal error in build: $e');
      debugPrint('❌ Stack: $stack');
      return const SizedBox.shrink();
    }
  }

  Widget _buildBlogCard(
    BuildContext context,
    String title,
    String description,
    String imageUrl,
    String url,
    bool isDark,
  ) {
    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        width: double.infinity, // Fill the carousel item width
        margin:
            EdgeInsets.symmetric(horizontal: 4.w), // Small gap between items
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: isDark ? Colors.grey[800] : Colors.grey[200],
                          child: Icon(
                            Icons.article,
                            size: 48.sp,
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                          ),
                        );
                      },
                    )
                  : Container(
                      color: isDark ? Colors.grey[800] : Colors.grey[200],
                      child: Icon(
                        Icons.article,
                        size: 48.sp,
                        color: isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                    ),
              // Gradient overlay
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(
                          alpha: 0.8), // Darker for better text readability
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyle(context).bodyText.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18.sp, // Slightly larger font
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gap(8.h),
                    Text(
                      description,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14.sp,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gap(12.h),
                    Row(
                      children: [
                        Text(
                          'View More',
                          style: AppTextStyle(context).bodyTextSmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.sp,
                              ),
                        ),
                        Gap(4.w),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 14.sp,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
