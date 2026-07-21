// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/models/common/blog_details.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/theme.dart';
import '../../../../controllers/common/blog_controller.dart';
import '../componants/blog_card.dart';

class BlogDetailsLayout extends ConsumerWidget {
  final int blogId;
  const BlogDetailsLayout({
    super.key,
    required this.blogId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blogDetailsState = ref.watch(blogDetailsProvder(blogId));
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Blog Details'),
      ),
      body: blogDetailsState.when(
        data: (data) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _BlogDetails(blogDetails: data),
              if (data.data.relatedBlogs.isNotEmpty) ...[
                Gap(16.h),
                _RelatedBlogsWidget(blogDetails: data),
              ],
            ],
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Text(error.toString()),
      ),
    );
  }
}

class _BlogDetails extends StatelessWidget {
  final BlogDetails blogDetails;
  const _BlogDetails({
    required this.blogDetails,
  });

  Future<void> _openExternalUrl() async {
    final url = blogDetails.data.blog.externalUrl;
    if (url.isNotEmpty) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasExternalUrl = blogDetails.data.blog.externalUrl.isNotEmpty;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: GlobalFunction.getContainerColor(),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            blogDetails.data.blog.title,
            style: AppTextStyle(context)
                .title
                .copyWith(fontWeight: FontWeight.w700),
          ),
          Gap(16.h),

          // Clickable thumbnail with View More overlay
          GestureDetector(
            onTap: hasExternalUrl ? _openExternalUrl : null,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                // Thumbnail
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: CachedNetworkImage(
                    imageUrl: blogDetails.data.blog.thumbnail,
                    height: 200.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 200.h,
                      color: colors(context).accentColor,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 200.h,
                      color: colors(context).accentColor,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                // View More overlay - positioned at bottom like home page
                if (hasExternalUrl)
                  Positioned(
                    left: 16.w,
                    bottom: 16.h,
                    child: Row(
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
                  ),
              ],
            ),
          ),
          Gap(16.h),

          // Description
          _flutterHtmlWidget(context),
        ],
      ),
    );
  }

  Widget _flutterHtmlWidget(BuildContext context) {
    bool isDark =
        Theme.of(context).scaffoldBackgroundColor == EcommerceAppColor.black;
    return Html(style: {
      "*": Style(
        color: isDark ? Colors.white : Colors.black,
        fontSize: FontSize(16.0),
      ),
    }, data: blogDetails.data.blog.description);
  }
}

class _RelatedBlogsWidget extends StatelessWidget {
  final BlogDetails blogDetails;
  const _RelatedBlogsWidget({required this.blogDetails});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            'Related Blogs',
            style: AppTextStyle(context).subTitle.copyWith(fontSize: 20.sp),
          ),
        ),
        Gap(16.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(
              blogDetails.data.relatedBlogs.length,
              (index) {
                final blog = blogDetails.data.relatedBlogs[index];
                return SizedBox(
                  width: MediaQuery.of(context).size.width - 40.w,
                  child: BlogCardWidget(blog: blog),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
