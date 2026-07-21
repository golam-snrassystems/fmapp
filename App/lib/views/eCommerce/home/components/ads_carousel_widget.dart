import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/views/eCommerce/home/components/featured_ad_widget.dart';

/// Auto-scrolling carousel for multiple ads
/// Shows single ad without carousel if only one ad is available
class AdsCarouselWidget extends StatefulWidget {
  final List<FeaturedAd> ads;
  final Color? backgroundColor;

  const AdsCarouselWidget({
    super.key,
    required this.ads,
    this.backgroundColor,
  });

  @override
  State<AdsCarouselWidget> createState() => _AdsCarouselWidgetState();
}

class _AdsCarouselWidgetState extends State<AdsCarouselWidget> {
  final Map<int, double> _aspectRatios = {};
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.ads.isEmpty) {
      return const SizedBox.shrink();
    }

    // Show single ad without carousel if only one ad
    if (widget.ads.length == 1) {
      final ad = widget.ads.first;
      double currentAspectRatio =
          _aspectRatios.isNotEmpty ? _aspectRatios.values.first : (16 / 9);

      return Container(
        decoration: BoxDecoration(
          color: widget.backgroundColor ?? Colors.transparent,
          border: Border.all(
            color: widget.backgroundColor ?? Colors.transparent,
            width: 0,
          ),
        ),
        padding: EdgeInsets.only(bottom: 16.h),
        child: AspectRatio(
          aspectRatio: currentAspectRatio,
          child: FeaturedAdWidget(
            featuredAd: ad,
            onAspectRatioCalculated: (ratio) {
              if (_aspectRatios[0] != ratio) {
                Future.microtask(() {
                  if (mounted) {
                    setState(() {
                      _aspectRatios[0] = ratio;
                    });
                  }
                });
              }
            },
          ),
        ),
      );
    }

    // Use the first available aspect ratio to prevent height jumping
    double currentAspectRatio =
        _aspectRatios.isNotEmpty ? _aspectRatios.values.first : (16 / 9);

     // Multiple ads - use carousel with auto-scroll
     return Container(
       decoration: BoxDecoration(
         color: widget.backgroundColor ?? Colors.transparent,
         border: Border.all(
           color: widget.backgroundColor ?? Colors.transparent,
           width: 0,
         ),
       ),
       child: Column(
         children: [
           CarouselSlider.builder(
             itemCount: widget.ads.length,
             options: CarouselOptions(
               aspectRatio: currentAspectRatio,
               viewportFraction: 1.0, // Full width
               autoPlay: true,
               autoPlayInterval:
                   const Duration(seconds: 4), // Slower than banner (typically 3s)
               autoPlayAnimationDuration: const Duration(milliseconds: 1000),
               enlargeCenterPage: false,
               enableInfiniteScroll: true,
               pauseAutoPlayOnTouch: true,
               pauseAutoPlayOnManualNavigate: true,
               onPageChanged: (index, reason) {
                 setState(() {
                   _currentIndex = index;
                 });
               },
             ),
             itemBuilder: (context, index, realIndex) {
               return FeaturedAdWidget(
                 featuredAd: widget.ads[index],
                 onAspectRatioCalculated: (ratio) {
                   // Store ratio and update UI if it's the current one
                   if (_aspectRatios[index] != ratio) {
                     Future.microtask(() {
                       if (mounted) {
                         setState(() {
                           _aspectRatios[index] = ratio;
                         });
                       }
                     });
                   }
                 },
               );
             },
           ),
           // Indicator markers (dots) underneath
           Padding(
             padding: EdgeInsets.only(top: 8.h, bottom: 20.h), // Increased bottom from 4.h to 20.h (4 + 16)
             child: Row(
               mainAxisAlignment: MainAxisAlignment.center,
               children: List.generate(
                 widget.ads.length,
                 (index) {
                   final isSelected = _currentIndex == index;
                   return AnimatedContainer(
                     duration: const Duration(milliseconds: 300),
                     margin: EdgeInsets.symmetric(horizontal: 2.w),
                     decoration: BoxDecoration(
                       color: isSelected
                           ? colors(context).primaryColor
                           : colors(context).primaryColor!.withValues(alpha: 0.2),
                       borderRadius: BorderRadius.circular(24.r),
                     ),
                     height: 10.h,
                     width: isSelected ? 18.w : 10.w,
                   );
                 },
               ),
             ),
           ),
         ],
       ),
     );
   }
}
