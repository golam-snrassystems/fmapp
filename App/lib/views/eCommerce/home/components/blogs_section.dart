import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/blog/blog_controller.dart';
import 'package:fishmongers/utils/is_dark_mode.dart';

class BlogsSection extends ConsumerWidget {
  const BlogsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🏗️ BlogsSection: Building widget...');
    
    try {
      bool isDark = isDarkMode();
      final blogsAsync = ref.watch(blogControllerProvider);
      debugPrint('📊 BlogsSection: blogsAsync state: ${blogsAsync.runtimeType}');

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
              padding: EdgeInsets.only(top: 24.h, bottom: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Text(
                      'Blogs',
                      style: AppTextStyle(context).title.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    height: 200.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      itemCount: blogs.length,
                      itemBuilder: (context, index) {
                        final blog = blogs[index];
                        return _buildBlogCard(
                          context,
                          blog.title,
                          blog.description,
                          blog.imageUrl ?? '',
                          blog.externalUrl,
                          isDark,
                          isLast: index == blogs.length - 1,
                        );
                      },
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
    bool isDark, {
    bool isLast = false,
  }) {
    return GestureDetector(
      onTap: () => _launchUrl(url),
      child: Container(
        width: 280.w,
        margin: EdgeInsets.only(right: isLast ? 0 : 16.w),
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
                      fit: BoxFit.cover,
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
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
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
                        fontSize: 16.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gap(8.h),
                    Text(
                      description,
                      style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Gap(8.h),
                    Row(
                      children: [
                        Text(
                          'Read More',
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
