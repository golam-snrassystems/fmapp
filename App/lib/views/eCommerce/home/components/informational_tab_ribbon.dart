import 'package:cached_network_image/cached_network_image.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/models/eCommerce/dashboard/informational_tab.dart';
import 'package:fishmongers/views/eCommerce/home/pages/informational_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class InformationalTabRibbon extends StatelessWidget {
  final InformationalTab tab;
  final Color? backgroundColor;

  const InformationalTabRibbon({
    super.key,
    required this.tab,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    if (tab.thumbnail == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.transparent,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: GestureDetector(
                onTap: tab.isClickable
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                InformationalDetailsView(tab: tab),
                          ),
                        );
                      }
                    : null,
                child: CachedNetworkImage(
                  imageUrl: tab.thumbnail!,
                  width: double.infinity,
                  fit: BoxFit.fitWidth,
                  placeholder: (context, url) => Container(
                    width: double.infinity,
                    height: 100.h,
                    color: colors(context).primaryColor?.withValues(alpha: 0.05),
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Gap(20.h),
        ],
      ),
    );
  }
}
