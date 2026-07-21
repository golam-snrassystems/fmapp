import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../config/app_constants.dart';
import '../../../../config/app_text_style.dart';
import '../../../../utils/global_function.dart';

class StorySection extends ConsumerWidget {
  final String title;
  final List<Story> stories;
  final Color? backgroundColor;

  const StorySection({
    super.key,
    required this.title,
    required this.stories,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (stories.isEmpty) {
      return const SizedBox.shrink();
    }

    final sectionColor = backgroundColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white);

    return Container(
      decoration: BoxDecoration(
        color: sectionColor,
        border: Border.all(
          color: sectionColor,
          width: 0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Text(
              title,
              style: AppTextStyle(context).title.copyWith(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: GlobalFunction.getAdaptiveTextColor(
                        backgroundColor: backgroundColor, context: context),
                  ),
            ),
          ),
          SizedBox(
            height: 180.h,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              scrollDirection: Axis.horizontal,
              itemCount: stories.length,
              itemBuilder: (context, index) {
                final story = stories[index];
                final bool canClick =
                    story.isClickable && story.variants.isNotEmpty;

                return GestureDetector(
                  onTap: canClick
                      ? () {
                          context.nav.pushNamed(
                            Routes.getStoryVariantsRouteName(
                                AppConstants.appServiceName),
                            arguments: story,
                          );
                        }
                      : null,
                  child: Container(
                    width: 150.w,
                    margin: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      image: story.thumbnail != null
                          ? DecorationImage(
                              image: NetworkImage(story.thumbnail!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      color: story.thumbnail == null ? Colors.grey[300] : null,
                    ),
                    child: story.thumbnail == null
                        ? Center(
                            child: Icon(
                              Icons.image,
                              size: 40.sp,
                              color: Colors.grey[600],
                            ),
                          )
                        : null,
                    // Container(
                    //     decoration: BoxDecoration(
                    //       borderRadius: BorderRadius.circular(12.r),
                    //       gradient: LinearGradient(
                    //         begin: Alignment.topCenter,
                    //         end: Alignment.bottomCenter,
                    //         colors: [
                    //           Colors.transparent,
                    //           Colors.black.withOpacity(0.3),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                  ),
                );
              },
            ),
          ),
          Gap(16.h),
        ],
      ),
    );
  }
}
